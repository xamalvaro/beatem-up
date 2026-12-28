#!/usr/bin/env python3
"""Draws the rooms he can walk into, already lit.

Each picture in assets/rooms holds the room twice: with all furniture closed,
and below that with all of it open. The game shows the closed one and copies
in each piece he has searched. The places of the pieces are also in
scripts/combat/room.gd. Run this again after changing a room. Needs Pillow and
numpy.
"""
import random
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

from draw_street import FONT

OUT = Path(__file__).resolve().parent.parent / "assets/rooms"

# Room coordinates run from -MARGIN, so the picture covers screen shake.
MARGIN = 16
WIDTH, HEIGHT = 320 + 2 * MARGIN, 212
# Everything is drawn to the hero's size: he is 32 tall, so a door is 38, a
# counter 15 and a tall shelf 40.
WALL_BOTTOM = 124
CEILING = 46
NIGHT = np.array([0.46, 0.46, 0.68])

INK = (14, 9, 26)
WOOD, WOOD_DARK, WOOD_LIGHT = (116, 74, 52), (84, 50, 42), (168, 112, 72)
STEEL, STEEL_DARK = (120, 128, 156), (78, 84, 114)
BRASS = (230, 184, 92)
WARM, MOON = (0.62, 0.5, 0.22), (0.25, 0.3, 0.6)
GOODS = [(214, 74, 64), (240, 220, 160), (92, 176, 124), (96, 150, 214), (226, 140, 70), (206, 206, 220), (170, 96, 180)]


class Room:
    """A picture being drawn, with the lights that will shine on it."""

    def __init__(self, wall, stripe, panel, trim, floor, seed, ceiling=(30, 28, 48)):
        random.seed(seed)
        self.art = Image.new("RGB", (WIDTH, HEIGHT), INK)
        self.glow = Image.new("RGB", (WIDTH, HEIGHT))
        self.draw, self.shine = ImageDraw.Draw(self.art), ImageDraw.Draw(self.glow)
        self.lights, self.lamps = [], []
        self.box(-16, CEILING, WIDTH, WALL_BOTTOM - CEILING, wall)
        for x in range(-16, 336, 6):
            self.box(x, CEILING, 1, WALL_BOTTOM - CEILING, stripe)
        self.box(-16, 104, WIDTH, 20, panel)
        self.box(-16, 104, WIDTH, 1, trim)
        self.box(-16, 122, WIDTH, 2, INK)
        self.box(-16, -16, WIDTH, CEILING + 16, ceiling)
        dark = tuple(c * 2 // 3 for c in ceiling)
        for x in range(-16, 336, 40):  # beams and pipes
            self.box(x, -16, 5, CEILING + 14, dark)
        for y in (18, 32):
            self.box(-16, y, WIDTH, 4, tuple(c * 3 // 2 for c in ceiling))
            self.box(-16, y + 4, WIDTH, 1, dark)
        self.box(-16, CEILING - 3, WIDTH, 3, dark)
        self.box(-16, CEILING, WIDTH, 1, INK)
        top, tall = WALL_BOTTOM, 8
        row = 0
        while top < 196:
            for column in range(30):
                self.box(column * 12 - 16, top, 12, tall, floor[(row + column) % 2])
            top += tall
            tall += 2
            row += 1
        for _ in range(24):
            self.box(random.randint(4, 312), random.randint(128, 176), random.randint(1, 2), 1, random.choice(GOODS))

    def box(self, x, y, w, h, colour, lit=False):
        if w > 0 and h > 0:
            corners = [x + MARGIN, y + MARGIN, x + MARGIN + w - 1, y + MARGIN + h - 1]
            self.draw.rectangle(corners, fill=colour)
            if lit:
                self.shine.rectangle(corners, fill=colour)

    def frame(self, x, y, w, h, colour):
        """A block with a dark edge."""
        self.box(x - 1, y - 1, w + 2, h + 2, INK)
        self.box(x, y, w, h, colour)

    def text(self, x, y, words, colour, lit=False):
        for i, letter in enumerate(words):
            for dot, filled in enumerate(FONT[letter]):
                if filled == "1":
                    self.box(x + i * 4 + dot % 3, y + dot // 3, 1, 1, colour, lit)

    def sign(self, x, y, words, colour, board=(24, 34, 58)):
        """A board hanging from the ceiling."""
        wide = len(words) * 4 + 5
        for at in (x + 3, x + wide - 4):
            self.box(at, CEILING, 1, y - CEILING, INK)
        self.frame(x, y, wide, 9, board)
        self.text(x + 3, y + 2, words, colour, True)

    def light(self, x, y, radius, colour, strength):
        self.lights.append((x, y, radius, colour, strength))

    def lamp(self, x, wide=26):
        """A strip light under the ceiling."""
        self.box(x - wide // 2, CEILING + 1, wide, 3, STEEL_DARK)
        self.box(x - wide // 2 + 1, CEILING + 4, wide - 2, 2, (236, 244, 255), True)
        self.lamps.append((x, CEILING))

    def street_door(self, x):
        """The way out. The street shines in through the glass."""
        top = WALL_BOTTOM - 38
        self.frame(x - 2, top, 23, 38, (52, 48, 78))
        self.box(x, top + 2, 19, 36, (30, 34, 66))
        self.box(x + 2, top + 4, 15, 19, (74, 92, 170))
        for i in range(6):
            self.box(x + 4 + i, top + 20 - i * 2, 1, 2, (118, 136, 206))
        self.box(x + 15, top + 24, 2, 5, BRASS)
        self.frame(x, top - 11, 19, 7, (24, 74, 52))
        self.text(x + 2, top - 10, "EXIT", (120, 255, 170), True)
        self.light(x + 9, top - 8, 26, (0.3, 1.0, 0.55), 0.5)
        self.light(x + 9, top + 14, 34, (0.4, 0.5, 1.0), 0.6)

    def shelf(self, x, w, tall, fullness, kind="mixed", back=(38, 32, 56)):
        """Shelves full of goods, standing against the wall."""
        top = WALL_BOTTOM - tall
        self.frame(x, top, w, tall, back)
        for y in range(top + 8, WALL_BOTTOM - 1, 8):
            self.goods(x + 1, w - 2, y, fullness, kind)
            self.box(x, y, w, 1, STEEL)
            for tag in range(x + 3, x + w - 3, 7):
                self.box(tag, y, 2, 1, (250, 240, 190))
        self.box(x, top, w, 1, STEEL)
        for side in (x, x + w - 1):
            self.box(side, top, 1, tall, STEEL_DARK)

    def goods(self, x, w, bottom, fullness, kind="mixed"):
        """A row of things: shops put the same thing side by side."""
        at = x
        while at < x + w - 3:
            colour, tall = random.choice(GOODS), random.choice([4, 5, 6])
            wide = {"bottles": 2, "boxes": 4}.get(kind) or random.choice([2, 3, 4])
            for _ in range(random.randint(2, 5)):
                if at + wide > x + w:
                    break
                if random.random() < fullness:
                    self.box(at, bottom - tall, wide, tall, colour)
                    self.box(at, bottom - tall, 1, tall, tuple(min(255, c + 36) for c in colour))
                    if kind == "bottles":
                        self.box(at, bottom - tall - 1, 1, 1, colour)
                    elif wide > 2:
                        self.box(at + 1, bottom - tall + 2, wide - 2, 1, (250, 246, 230))
                at += wide + (1 if wide > 2 else 0)
            at += 1

    def counter(self, x, w, front, side, cover, tall=15):
        top = WALL_BOTTOM + 3 - tall
        self.frame(x, top, w, tall, front)
        for plank in range(x + 6, x + w - 3, 8):
            self.box(plank, top + 3, 1, tall - 4, side)
        self.box(x - 1, top - 2, w + 2, 2, cover)
        self.box(x - 1, top - 3, w + 2, 1, INK)

    def lit_picture(self):
        across, down = np.meshgrid(np.arange(WIDTH) - MARGIN, np.arange(HEIGHT) - MARGIN)
        level = np.ones((HEIGHT, WIDTH, 3)) * NIGHT
        for x, y in self.lamps:
            cone = np.clip((32 + (down - y) * 0.6 - np.abs(across - x)) / 30, 0, 1) * (down > y + 5) * np.clip(1.25 - (down - y) / 190, 0, 1)
            level += (cone * cone * (3 - 2 * cone))[..., None] * np.array(WARM)
        for x, y, radius, colour, strength in self.lights:
            level += (np.clip(1 - np.hypot(across - x, (down - y) * 1.1) / radius, 0, 1) ** 1.5 * strength)[..., None] * np.array(colour)
        # The street light falls in through the door.
        beam = np.clip(1 - np.abs(across - 24 - (down - WALL_BOTTOM) * 0.55) / 16, 0, 1) * (down > WALL_BOTTOM)
        level += beam[..., None] * np.array(MOON)
        art = np.asarray(self.art) * np.minimum(level, 1.5)
        halo = np.asarray(self.glow.filter(ImageFilter.GaussianBlur(4))).astype(float)
        return Image.fromarray(np.clip(art + halo * 0.5, 0, 255).astype("uint8"))


def cupboard(room, x, w, tall, colour, dark, light, is_open, shelves=4):
    """A cupboard or locker whose door swings to the left."""
    y = WALL_BOTTOM + 1 - tall
    room.frame(x, y, w, tall, colour)
    room.box(x, y, w, 1, light)
    if is_open:
        room.box(x + 1, y + 2, w - 2, tall - 3, INK)
        for i in range(1, shelves):
            room.box(x + 1, y + 2 + i * (tall - 3) // shelves, w - 2, 1, dark)
        room.frame(x - 4, y + 1, 4, tall - 1, dark)
    else:
        for i in range(3):
            room.box(x + 3, y + 4 + i * 2, w - 6, 1, dark)
        room.box(x + w - 3, y + tall // 2, 1, 3, light)


def carton(room, x, is_open, bottom=WALL_BOTTOM + 3):
    room.frame(x, bottom - 11, 17, 11, (176, 128, 80))
    room.box(x + 8, bottom - 11, 2, 11, (206, 160, 106))
    if is_open:
        room.box(x + 1, bottom - 11, 15, 3, INK)
        for side in (x - 4, x + 17):
            room.frame(side, bottom - 12, 4, 2, (206, 160, 106))
    else:
        room.box(x, bottom - 11, 17, 1, (226, 184, 130))


def till(room, x, top, is_open):
    room.frame(x, top - 7, 11, 7, STEEL)
    room.box(x + 1, top - 6, 5, 2, (90, 230, 150), True)
    room.box(x + 1, top - 2, 9, 1, STEEL_DARK)
    if is_open:
        room.frame(x - 2, top - 2, 14, 3, STEEL_DARK)
        room.box(x - 1, top - 2, 12, 1, INK)


def grocery(is_open):
    room = Room((96, 128, 122), (84, 114, 112), (72, 98, 104), (196, 220, 200), ((132, 140, 158), (112, 120, 142)), 4)
    room.street_door(14)
    room.shelf(46, 58, 40, 0.9, "boxes")
    room.shelf(107, 58, 40, 0.85)
    room.shelf(168, 34, 40, 0.8, "bottles")
    room.sign(62, 57, "SNACKS", (255, 206, 84))
    room.sign(124, 57, "SOUP", (255, 206, 84))
    # Fridges along the wall.
    for i, x in enumerate((206, 225, 244)):
        room.frame(x, 82, 18, 42, (206, 214, 226))
        room.box(x + 2, 86, 14, 34, (120, 170, 200), True)
        for y in (94, 102, 110, 118):
            room.goods(x + 2, 14, y, 0.8, "bottles")
            room.box(x + 2, y, 14, 1, (216, 236, 244))
        if i == 1 and is_open:
            room.frame(x - 4, 85, 4, 37, (150, 176, 206))
        else:
            room.box(x + 14, 98, 1, 8, INK)
    room.sign(219, 57, "COLD", (120, 230, 255))
    room.light(234, 102, 50, (0.6, 0.85, 1.0), 0.7)
    # The checkout.
    room.counter(270, 40, (178, 62, 58), (132, 44, 48), (220, 224, 232))
    room.box(272, 108, 18, 1, INK)
    till(room, 294, 109, is_open)
    room.box(302, 78, 1, 31, STEEL_DARK)
    room.frame(299, 72, 7, 7, (90, 230, 150))
    room.text(301, 73, "1", INK)
    # A shopping cart somebody left, and a carton to stock the shelves from.
    carton(room, 74, is_open)
    room.box(140, 113, 17, 1, STEEL)
    for y in (115, 117, 119, 121):
        room.box(141 + (y - 115) // 3, y, 15 - (y - 115) // 3, 1, STEEL)
    for x in range(142, 157, 3):
        room.box(x, 114, 1, 8, STEEL)
    room.box(137, 111, 4, 1, (214, 74, 64))
    room.box(143, 123, 13, 1, STEEL_DARK)
    for x in (143, 154):
        room.box(x, 125, 2, 2, INK)
    room.lamp(84)
    room.lamp(176)
    room.lamp(286)
    return room


def drawers(room, x, top, is_open, colour=WOOD, dark=WOOD_DARK, light=WOOD_LIGHT):
    """Two small drawers in the front of a counter."""
    for i, y in enumerate((top, top + 6)):
        room.frame(x, y, 14, 4, colour)
        if is_open:
            room.box(x, y, 14, 2, INK)
            room.frame(x - 1, y + 2, 16, 3, light)
            room.box(x + 5, y + 3, 4, 1, dark)
        else:
            room.box(x + 5, y + 1, 4, 1, BRASS)


def picture(room, x, y, w, h, sky, land):
    room.frame(x, y, w, h, BRASS)
    room.box(x + 1, y + 1, w - 2, h - 2, sky)
    room.box(x + 1, y + h // 2 + 1, w - 2, h // 2 - 2, land)


def pizza(is_open):
    room = Room((168, 96, 68), (150, 82, 62), (86, 98, 84), (232, 214, 176), ((158, 66, 62), (184, 172, 156)), 21, (44, 30, 36))
    room.street_door(14)
    for x in (44, 54, 64):  # pans on the wall
        room.box(x + 2, 74, 1, 4, INK)
        room.frame(x, 78, 6, 6, STEEL)
        room.box(x + 1, 79, 4, 4, STEEL_DARK)
    # A stack of pizza boxes.
    for i in range(6):
        room.frame(44 + i % 2, 122 - i * 3, 17, 2, (226, 206, 170))
        room.box(51 + i % 2, 122 - i * 3, 3, 2, (206, 60, 56))
    if is_open:
        room.frame(44, 95, 17, 9, (240, 222, 188))
        room.box(48, 97, 9, 5, (206, 60, 56))
        room.box(45, 105, 15, 1, INK)
    # The brick oven, still burning.
    room.frame(76, 84, 50, 40, (128, 70, 56))
    for y in range(84, 124, 4):
        for x in range(76 + y // 4 % 2 * 4, 126, 8):
            room.box(x, y, 1, 3, (92, 48, 46))
        room.box(76, y + 3, 50, 1, (92, 48, 46))
    room.box(90, CEILING, 22, 84 - CEILING, (112, 60, 52))
    room.box(90, CEILING, 1, 84 - CEILING, INK)
    room.box(111, CEILING, 1, 84 - CEILING, INK)
    room.box(74, 106, 54, 2, (206, 190, 164))
    room.frame(86, 91, 30, 15, INK)
    for i in range(13):
        x, tall = 88 + i * 2, random.randint(3, 9)
        room.box(x, 106 - tall, 2, tall, (255, 120, 40), True)
        room.box(x, 106 - tall // 2, 2, tall // 2, (255, 210, 90), True)
    room.frame(91, 111, 20, 12, INK if is_open else STEEL)  # the wood store
    if is_open:
        room.box(92, 120, 18, 2, WOOD)
        room.frame(87, 111, 4, 12, STEEL_DARK)
    else:
        room.box(99, 115, 4, 1, BRASS)
    room.light(101, 100, 84, (1.0, 0.55, 0.2), 1.0)
    # The counter, with a pizza waiting.
    room.counter(144, 74, (74, 108, 88), (56, 84, 74), (226, 214, 188))
    room.box(152, 107, 16, 2, STEEL)
    room.box(153, 105, 14, 2, (240, 196, 96))
    for x in (155, 159, 163):
        room.box(x, 105, 2, 1, (206, 60, 56))
    till(room, 200, 109, False)
    room.frame(146, 62, 44, 22, (36, 48, 44))  # the menu
    room.text(150, 64, "PIZZA", (255, 206, 84))
    for y in (72, 75, 78, 81):
        room.box(149, y, random.randint(14, 24), 1, (226, 226, 210))
        room.box(182, y, 5, 1, (255, 206, 84))
    # A table and two chairs.
    room.box(236, 111, 24, 2, (206, 60, 56))
    room.box(247, 113, 2, 13, STEEL)
    room.box(243, 126, 10, 1, STEEL_DARK)
    for x, back in ((228, 228), (262, 268)):
        room.box(x, 116, 8, 2, WOOD_LIGHT)
        room.box(back, 105, 2, 12, WOOD_LIGHT)
        room.box(x, 118, 1, 8, WOOD_DARK)
        room.box(x + 7, 118, 1, 8, WOOD_DARK)
    picture(room, 234, 68, 26, 16, (240, 206, 140), (92, 140, 96))
    cupboard(room, 284, 20, 39, (170, 184, 196), (104, 116, 140), (226, 234, 240), is_open)
    room.lamp(168)
    room.lamp(262)
    return room


def hotel(is_open):
    room = Room((122, 62, 68), (106, 50, 60), (78, 46, 50), (214, 158, 92), ((116, 62, 68), (100, 50, 62)), 8, (40, 26, 38))
    room.street_door(14)
    # A suitcase somebody left, and a palm.
    room.frame(46, 114, 19, 12, (156, 96, 58))
    for x in (49, 61):
        room.box(x, 114, 1, 12, (104, 62, 46))
    if is_open:
        room.frame(46, 105, 19, 8, (184, 122, 78))
        room.box(47, 106, 17, 6, (92, 60, 74))
        room.box(47, 114, 17, 3, INK)
        room.box(50, 113, 5, 3, (96, 150, 214))
        room.box(57, 113, 5, 3, (226, 220, 200))
    else:
        room.box(52, 111, 7, 1, INK)
        room.box(52, 112, 1, 2, INK)
        room.box(58, 112, 1, 2, INK)
        room.box(54, 118, 3, 2, BRASS)
    room.frame(76, 114, 10, 11, (190, 110, 70))
    room.box(80, 98, 2, 16, (96, 70, 48))
    for x, y in ((74, 96), (77, 92), (81, 90), (84, 93), (86, 97)):
        room.box(x, y, 5, 2, (72, 150, 92))
        room.box(x + 1, y + 2, 2, 5, (52, 116, 76))
    picture(room, 48, 70, 18, 13, (92, 120, 160), (52, 78, 66))
    # The front desk, with the keys behind it.
    room.frame(118, 74, 54, 25, WOOD_DARK)
    for row in range(3):
        for column in range(9):
            x, y = 120 + column * 6, 76 + row * 8
            room.box(x, y, 4, 6, (44, 28, 34))
            if random.random() < 0.6:
                room.box(x + 1, y + 1, 1, 3, BRASS)
    room.counter(108, 76, (132, 78, 52), (92, 52, 42), (204, 142, 86), 16)
    for x in (112, 174):  # desk lamps
        room.box(x + 2, 103, 1, 5, BRASS)
        room.box(x, 100, 5, 3, (90, 220, 150), True)
        room.light(x + 2, 103, 26, (0.6, 1.0, 0.6), 0.6)
    room.box(144, 106, 4, 2, BRASS)  # the bell
    drawers(room, 139, 113, is_open, (132, 78, 52), (92, 52, 42), (204, 142, 86))
    room.sign(131, 56, "HOTEL", (92, 226, 255))
    # The lift.
    room.frame(204, 82, 34, 42, (88, 72, 86))
    room.frame(214, 74, 13, 5, INK)
    room.box(219, 76, 3, 1, (90, 255, 130) if is_open else (255, 90, 70), True)
    room.box(207, 85, 28, 39, (110, 58, 62))
    if is_open:
        room.box(211, 88, 20, 16, (134, 74, 74))
        room.box(211, 106, 20, 1, BRASS)
        room.box(215, 115, 11, 8, (176, 128, 80))
        room.box(215, 115, 11, 1, INK)
    for x, w in (((207, 4), (231, 4)) if is_open else ((207, 14), (221, 14))):
        room.box(x, 85, w, 39, (158, 130, 92))
        room.box(x, 85, 1, 39, (92, 72, 60))
    # An armchair under a painting.
    room.frame(262, 104, 26, 14, (52, 104, 98))
    room.box(265, 112, 20, 5, (72, 134, 122))
    for x in (259, 286):
        room.frame(x, 109, 5, 14, (52, 104, 98))
    room.box(264, 118, 22, 5, (40, 80, 80))
    picture(room, 262, 72, 26, 17, (160, 110, 90), (74, 60, 84))
    for x in range(92, 300):  # the long rug
        room.box(x, 134, 1, 1, BRASS if x % 4 < 2 else (150, 40, 52))
        room.box(x, 135, 1, 13, (134, 36, 50) if x % 16 > 1 else (158, 58, 62))
        room.box(x, 148, 1, 1, BRASS if x % 4 < 2 else (150, 40, 52))
    room.lamp(84)
    room.lamp(178)
    room.lamp(274)
    return room


def washer(room, x, is_open, wash):
    room.frame(x, 104, 19, 20, (196, 206, 220))
    room.box(x, 104, 19, 4, (140, 152, 180))
    room.box(x + 2, 105, 4, 2, (90, 230, 150), True)
    room.box(x + 14, 105, 2, 2, INK)
    left, top = x + 3 + MARGIN, 109 + MARGIN
    room.draw.ellipse([left, top, left + 12, top + 12], fill=(104, 116, 146))
    room.draw.ellipse([left + 2, top + 2, left + 10, top + 10], fill=INK if is_open else (64, 100, 150))
    if is_open:
        room.frame(x + 17, 110, 3, 12, (150, 176, 206))
    else:
        room.box(x + 6, 116, 7, 3, wash)
        room.box(x + 7, 112, 2, 1, (190, 220, 246))


def laundry(is_open):
    room = Room((100, 126, 140), (86, 110, 126), (70, 90, 114), (206, 222, 222), ((96, 112, 138), (80, 94, 122)), 30)
    room.street_door(14)
    # A basket of clothes.
    room.frame(48, 115, 19, 11, (210, 176, 112))
    for x in range(50, 66, 3):
        room.box(x, 117, 1, 8, (156, 120, 80))
    if is_open:
        room.box(49, 115, 17, 2, INK)
        room.box(42, 125, 6, 2, (90, 130, 200))
        room.box(68, 124, 6, 3, (206, 74, 74))
    else:
        room.box(50, 111, 7, 4, (90, 130, 200))
        room.box(56, 110, 8, 5, (206, 74, 74))
        room.box(53, 113, 8, 2, (230, 220, 190))
    # A row of washers, with dryers stacked on top.
    for i in range(6):
        x = 86 + i * 21
        room.frame(x, 82, 19, 20, (176, 188, 206))
        room.box(x, 82, 19, 3, (124, 136, 166))
        room.box(x + 13, 83, 4, 1, (255, 206, 84), True)
        left, top = x + 3 + MARGIN, 87 + MARGIN
        room.draw.ellipse([left, top, left + 12, top + 12], fill=(104, 116, 146))
        room.draw.ellipse([left + 2, top + 2, left + 10, top + 10], fill=(44, 48, 76))
        washer(room, x, is_open and i == 2, ((150, 70, 80), (90, 120, 90), (120, 90, 140), (206, 74, 74), (90, 130, 200), (230, 220, 190))[i])
    room.sign(130, 57, "WASH 24", (140, 255, 130))
    room.light(148, 100, 80, (0.6, 0.9, 1.0), 0.4)
    # A folding table.
    room.box(224, 111, 34, 2, (226, 230, 236))
    for x in (226, 255):
        room.box(x, 113, 1, 13, STEEL)
    for i, colour in enumerate(((206, 74, 74), (90, 130, 200), (230, 220, 190))):
        room.box(228, 108 - i * 2, 11, 2, colour)
    room.box(245, 104, 6, 7, (96, 150, 214))
    room.box(247, 102, 2, 2, (240, 240, 246))
    # Clothes on a line.
    room.box(222, 72, 44, 1, (214, 214, 222))
    for x, w, h, colour in ((226, 9, 11, (206, 74, 74)), (239, 7, 14, (90, 130, 200)), (250, 11, 10, (230, 220, 190))):
        room.frame(x, 73, w, h, colour)
        room.box(x + w // 2, 75, 1, h - 3, tuple(c * 3 // 4 for c in colour))
    # The soap machine.
    room.frame(278, 84, 24, 40, (72, 88, 168))
    room.box(278, 84, 24, 1, (124, 144, 220))
    room.box(280, 87, 14, 20, (120, 170, 210), True)
    for y in (93, 100, 107):
        room.goods(280, 14, y, 0.8)
        room.box(280, y, 14, 1, STEEL_DARK)
    room.box(297, 90, 2, 6, INK)
    room.frame(280, 112, 16, 6, INK if is_open else (46, 56, 112))
    if is_open:
        room.frame(280, 119, 16, 2, (124, 144, 220))
    room.light(288, 98, 40, (0.5, 0.7, 1.0), 0.8)
    room.lamp(96)
    room.lamp(200)
    room.lamp(290)
    return room


def drugstore(is_open):
    room = Room((66, 116, 106), (54, 98, 92), (44, 78, 78), (160, 206, 180), ((90, 98, 128), (74, 80, 110)), 4)
    room.street_door(14)
    cupboard(room, 48, 17, 38, (150, 62, 70), (100, 42, 56), (210, 106, 106), is_open)
    if not is_open:
        room.box(54, 101, 5, 1, (240, 236, 226))
        room.box(56, 99, 1, 5, (240, 236, 226))
    room.shelf(76, 50, 40, 0.7)
    # The counter, with the medicine behind it.
    room.frame(140, 74, 66, 32, (70, 54, 58))
    room.box(140, 74, 66, 32, (112, 84, 50), True)
    for y in (82, 90, 98):
        room.goods(142, 62, y, 0.75, "bottles")
        room.box(140, y, 66, 1, (150, 106, 76))
    room.counter(134, 78, WOOD, WOOD_DARK, WOOD_LIGHT, 16)
    drawers(room, 164, 113, is_open)
    till(room, 192, 108, False)
    for x, y, w, h in ((172, 55, 3, 11), (168, 59, 11, 3)):
        room.box(x - 1, y - 1, w + 2, h + 2, INK)
    for x, y, w, h in ((172, 55, 3, 11), (168, 59, 11, 3)):
        room.box(x, y, w, h, (90, 255, 150), True)
    room.light(173, 86, 60, (1.0, 0.8, 0.5), 0.7)
    room.light(173, 60, 40, (0.3, 1.0, 0.55), 0.7)
    room.shelf(224, 40, 40, 0.5, "boxes")
    # Scales, and a carton that was never unpacked.
    room.frame(273, 92, 8, 9, (220, 224, 232))
    room.box(276, 94, 1, 4, (206, 60, 56))
    room.box(276, 101, 2, 21, STEEL)
    room.frame(270, 122, 14, 3, STEEL_DARK)
    carton(room, 290, is_open)
    room.lamp(98)
    room.lamp(254)
    return room


def cinema(is_open):
    room = Room((112, 50, 72), (96, 40, 64), (62, 38, 58), (226, 176, 92), ((80, 52, 90), (66, 42, 78)), 41, (36, 22, 40))
    room.street_door(14)
    # A bin under the film posters.
    room.frame(50, 111, 13, 15, STEEL_DARK)
    room.box(50, 120, 13, 1, STEEL)
    if is_open:
        room.box(51, 111, 11, 2, INK)
        room.frame(65, 123, 12, 3, STEEL)
    else:
        room.frame(49, 108, 15, 3, STEEL)
        room.box(54, 106, 5, 2, STEEL_DARK)
    for x, sky, shape in ((46, (60, 90, 150), (240, 220, 160)), (66, (150, 60, 54), INK), (86, (70, 120, 90), (226, 230, 240))):
        room.frame(x, 74, 14, 20, BRASS)
        room.box(x + 1, 75, 12, 18, sky)
        room.box(x + 5, 80, 4, 4, shape)
        room.box(x + 4, 84, 6, 7, shape)
        room.box(x + 3, 76, 8, 1, (240, 236, 226))
    # The snack stand.
    room.counter(112, 62, (178, 52, 58), (238, 220, 190), BRASS)
    for x in range(112, 174, 8):
        room.box(x, 113, 4, 14, (232, 214, 184))
    room.frame(117, 85, 18, 24, (206, 60, 56))
    room.box(119, 88, 14, 14, (255, 216, 130), True)
    for _ in range(30):
        room.box(random.randint(119, 131), random.randint(96, 101), 1, 1, random.choice([(255, 244, 200), (210, 170, 90)]))
    room.box(124, 88, 4, 3, STEEL)
    for x in (141, 146, 151):
        room.frame(x, 104, 3, 5, (238, 232, 220))
        room.box(x + 1, 104, 1, 5, (206, 60, 56))
    drawers(room, 152, 114, is_open, (178, 52, 58), (120, 34, 46), (226, 96, 90))
    room.sign(129, 57, "SNACKS", (255, 206, 84))
    room.light(126, 95, 50, (1.0, 0.8, 0.45), 0.8)
    # The way to the screen.
    room.frame(196, 66, 58, 58, INK)
    for x in range(196, 254):
        fold = x % 6
        room.box(x, 66, 1, 58, (170 - fold * 12, 36, 50))
    room.box(224, 70, 2, 54, INK)
    room.box(192, 62, 66, 6, BRASS)
    for x in range(196, 256, 8):
        room.box(x, 64, 2, 2, (255, 236, 170), True)
    room.light(225, 68, 54, (1.0, 0.7, 0.4), 0.7)
    for x in (186, 262):  # rope posts
        room.box(x, 110, 2, 15, BRASS)
        room.box(x - 1, 125, 4, 1, BRASS)
        room.box(x - 1, 108, 4, 2, BRASS)
    cupboard(room, 282, 18, 38, (84, 92, 150), (54, 58, 104), (136, 146, 206), is_open)
    room.lamp(66)
    room.lamp(280)
    return room


def bar(is_open):
    room = Room((82, 64, 94), (68, 52, 82), (68, 46, 50), (160, 112, 84), ((98, 70, 62), (82, 58, 56)), 15, (30, 22, 40))
    room.street_door(14)
    # Beer crates under a neon glass.
    for y in (112, 119):
        room.frame(46, y, 20, 6, (190, 72, 58))
        room.box(52, y + 2, 8, 1, INK)
    for i in range(5):
        room.box(48 + i * 4, 112 if is_open else 108, 2, 2 if is_open else 4, INK if is_open else (92, 176, 124))
    for i in range(6):
        room.box(50 + i, 74 + i, 1, 1, (255, 92, 168), True)
        room.box(61 - i, 74 + i, 1, 1, (255, 92, 168), True)
    room.box(49, 73, 14, 1, (255, 92, 168), True)
    room.box(55, 80, 2, 8, (92, 226, 255), True)
    room.box(51, 88, 10, 1, (92, 226, 255), True)
    room.box(60, 70, 2, 2, (140, 255, 130), True)
    room.light(56, 80, 44, (1.0, 0.35, 0.7), 0.9)
    # Bottles behind the bar.
    room.frame(92, 70, 96, 36, (44, 28, 44))
    room.box(93, 71, 94, 34, (60, 40, 74), True)
    for y in (80, 90, 100):
        room.goods(95, 90, y, 0.9, "bottles")
        room.box(92, y, 96, 1, WOOD_LIGHT)
    room.counter(84, 112, (104, 60, 48), (74, 40, 38), (190, 118, 70), 17)
    for x in (104, 109, 114):  # beer taps
        room.box(x, 101, 2, 6, BRASS)
        room.box(x, 99, 2, 2, random.choice(GOODS))
    for x in (94, 152, 166, 184):  # glasses
        room.box(x, 104, 3, 4, (176, 200, 220))
        room.box(x + 1, 105, 1, 2, (226, 160, 70))
    room.frame(128, 112, 18, 13, STEEL)  # a fridge under the bar
    if is_open:
        room.box(129, 113, 16, 11, (150, 200, 220), True)
        room.box(129, 118, 16, 1, STEEL_DARK)
        room.frame(147, 113, 3, 12, STEEL_DARK)
    else:
        room.box(129, 113, 16, 1, (180, 190, 214))
        room.box(131, 115, 1, 7, STEEL_DARK)
        room.box(140, 115, 3, 1, (92, 226, 255), True)
    for x in (90, 104, 158, 172, 184):  # stools
        room.box(x, 115, 9, 1, INK)
        room.box(x, 116, 9, 2, (178, 50, 60))
        room.box(x + 4, 118, 1, 9, STEEL)
        room.box(x + 2, 127, 5, 1, STEEL_DARK)
    # A dartboard and a small table.
    left, top = 220 + MARGIN, 76 + MARGIN
    for grow, colour in ((0, INK), (1, (226, 206, 160)), (3, (190, 60, 56)), (5, (72, 130, 92)), (7, INK)):
        room.draw.ellipse([left + grow, top + grow, left + 15 - grow, top + 15 - grow], fill=colour)
    room.box(216, 112, 24, 2, WOOD_LIGHT)
    room.box(227, 114, 2, 12, WOOD_DARK)
    room.box(223, 126, 10, 1, WOOD_DARK)
    room.box(221, 108, 3, 4, (226, 160, 70))
    room.box(231, 108, 3, 4, (226, 160, 70))
    # The jukebox.
    room.frame(266, 90, 22, 35, (150, 62, 48))
    room.box(268, 92, 18, 11, (255, 196, 96), True)
    room.box(271, 94, 12, 7, (60, 40, 74))
    for i, colour in enumerate(((255, 92, 168), (92, 226, 255), (140, 255, 130))):
        room.box(268 + i * 6, 105, 5, 2, colour, True)
    if is_open:
        room.box(268, 109, 18, 14, INK)
        room.box(271, 119, 5, 2, BRASS)
        room.frame(263, 109, 4, 14, (84, 34, 38))
    else:
        for y in range(110, 123, 3):
            room.box(269, y, 16, 1, (84, 34, 38))
    room.light(277, 98, 46, (1.0, 0.7, 0.4), 0.9)
    room.light(140, 86, 80, (0.7, 0.4, 1.0), 0.7)
    room.lamp(228)
    return room


def open_sign():
    """A small green sign that hangs over every door he can enter."""
    sign = Image.new("RGBA", (37, 25))
    draw = ImageDraw.Draw(sign)
    halo = Image.new("RGBA", sign.size)
    ImageDraw.Draw(halo).rectangle([9, 9, 27, 15], fill=(70, 255, 140, 150))
    sign.alpha_composite(halo.filter(ImageFilter.GaussianBlur(4)))
    draw.rectangle([8, 7, 28, 17], fill=INK)
    draw.rectangle([9, 8, 27, 16], fill=(18, 58, 44))
    for i, letter in enumerate(("111101101101111", "111101111100100", "111100110100111", "111101101101101")):
        for dot, filled in enumerate(letter):
            if filled == "1":
                draw.point((11 + i * 4 + dot % 3, 10 + dot // 3), fill=(140, 255, 180))
    return sign


def main():
    OUT.mkdir(exist_ok=True)
    for room in (pizza, hotel, laundry, drugstore, cinema, bar, grocery):
        both = Image.new("RGB", (WIDTH, HEIGHT * 2))
        for i, is_open in enumerate((False, True)):
            both.paste(room(is_open).lit_picture(), (0, HEIGHT * i))
        both.save(OUT / f"{room.__name__}.png")
    open_sign().save(OUT / "open_sign.png")


if __name__ == "__main__":
    main()
