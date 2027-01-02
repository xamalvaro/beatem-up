#!/usr/bin/env python3
"""Draws the Old Gym, the street of level 2, already lit.

It is five screens long: the entrance and lockers, the training floor, the
weights, the Doc's hall, and the ring. Writes assets/gym/gym.png. Needs Pillow
and numpy.
"""
import random
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

import draw_rooms
from draw_rooms import (BRASS, CEILING, INK, MARGIN, STEEL, STEEL_DARK,
                        WALL_BOTTOM, WOOD, WOOD_DARK, WOOD_LIGHT, Room)
from draw_street import FONT

OUT = Path(__file__).resolve().parent.parent / "assets/gym"
LENGTH = 1600
RING = 1280  # where the ring's screen starts
RED, CREAM, BLUE = (186, 48, 54), (236, 226, 200), (70, 104, 190)
LEATHER, LEATHER_LIGHT = (140, 54, 46), (196, 92, 70)
SICK = (120, 255, 130)
FONT.setdefault("J", "001001001101111")

draw_rooms.WIDTH = LENGTH + 2 * MARGIN


class Gym(Room):
    def __init__(self, seed):
        random.seed(seed)
        size = (draw_rooms.WIDTH, draw_rooms.HEIGHT)
        self.art, self.glow = Image.new("RGB", size, INK), Image.new("RGB", size)
        self.draw, self.shine = ImageDraw.Draw(self.art), ImageDraw.Draw(self.glow)
        self.lights, self.lamps = [], []
        self.roof()
        self.wall()
        self.floor()

    def roof(self):
        self.box(-16, -16, size_x(), CEILING + 16, (34, 26, 42))
        for x in range(-16, LENGTH + 16, 80):  # iron trusses
            self.box(x, -16, 4, CEILING + 16, (54, 44, 64))
            for i in range(0, 76, 2):
                self.box(x + 4 + i, 12 + abs(38 - i) * 26 // 38, 2, 2, (50, 40, 60))
        self.box(-16, 9, size_x(), 3, (66, 54, 76))
        self.box(-16, 39, size_x(), 3, (66, 54, 76))

    def wall(self):
        for row, y in enumerate(range(CEILING, 104, 4)):
            for x in range(-16 - row % 2 * 5, LENGTH + 16, 10):
                shade = random.randint(-9, 9)
                self.box(x, y, 9, 3, (124 + shade, 70 + shade // 2, 62 + shade // 2))
        for _ in range(60):  # plaster that is still up
            x, y = random.randint(0, LENGTH), random.randint(50, 94)
            for i in range(random.randint(2, 4)):
                self.box(x + random.randint(-4, 4), y + i * 2, random.randint(8, 22), 3, (150, 122, 104))
        self.box(-16, 104, size_x(), 18, (48, 66, 70))
        self.box(-16, 103, size_x(), 2, (150, 160, 140))
        for x in range(-16, LENGTH + 16, 16):
            self.box(x, 106, 1, 16, (38, 54, 60))
        self.box(-16, 122, size_x(), 2, INK)

    def floor(self):
        top, tall = WALL_BOTTOM, 5
        row = 0
        while top < 196:
            x = -16 - row * 23 % 60
            while x < LENGTH + 16:
                wide, shade = random.randint(44, 78), random.randint(-8, 8)
                self.box(x, top, wide, tall, (140 + shade, 92 + shade, 64 + shade // 2))
                self.box(x, top, 1, tall, (88, 54, 46))
                x += wide
            self.box(-16, top + tall - 1, size_x(), 1, (96, 60, 50))
            top += tall
            tall += 1
            row += 1

    def window(self, x, w=44):
        """A high window with the night behind it."""
        self.frame(x, 52, w, 24, (70, 90, 170))
        for i in range(8):
            self.box(x + 6 + i, 72 - i * 2, 2, 2, (110, 130, 210))
        for at in range(x + 10, x + w, 11):
            self.box(at, 52, 1, 24, INK)
        self.box(x, 63, w, 1, INK)
        self.box(x - 2, 77, w + 4, 2, STEEL_DARK)
        self.light(x + w // 2, 70, 56, (0.3, 0.4, 0.9), 0.7)

    def poster(self, x, y, back, ink, first, second):
        self.frame(x, y, 31, 34, back)
        self.text(x + 16 - len(first) * 2, y + 2, first, ink)
        # Two boxers, facing each other.
        for at, way, trunks in ((x + 9, 1, RED), (x + 21, -1, BLUE)):
            self.box(at - 1, y + 10, 4, 4, INK)
            self.box(at - 2, y + 14, 6, 6, (206, 160, 128))
            self.box(at + (4 if way > 0 else -4), y + 14, 2, 3, trunks)
            self.box(at - 2, y + 20, 6, 4, trunks)
        self.text(x + 16 - len(second) * 2, y + 27, second, ink)

    def heavy_bag(self, x, colour=LEATHER, light=LEATHER_LIGHT, patched=False):
        for y in range(CEILING - 6, 88, 2):
            self.box(x + 5, y, 1, 1, STEEL)
        for i in range(4):
            self.box(x + 5 - i, 88 + i, 1, 1, STEEL)
            self.box(x + 5 + i, 88 + i, 1, 1, STEEL)
        self.frame(x, 92, 11, 32, colour)
        self.box(x + 1, 92, 2, 32, light)
        self.box(x + 9, 92, 2, 32, tuple(c * 2 // 3 for c in colour))
        for y in (95, 119):
            self.box(x, y, 11, 1, INK)
        if patched:
            self.box(x + 2, 104, 7, 5, STEEL)
            self.box(x + 2, 106, 7, 1, STEEL_DARK)
        self.box(x - 1, 133, 13, 2, (72, 44, 42))

    def speed_bag(self, x):
        self.frame(x - 8, 84, 19, 3, WOOD)
        self.box(x + 1, 87, 1, 3, STEEL)
        self.frame(x - 1, 90, 5, 6, LEATHER)
        self.box(x, 96, 3, 2, LEATHER)
        self.box(x, 91, 1, 3, LEATHER_LIGHT)

    def locker(self, x, is_open=False, number="1"):
        self.frame(x, WALL_BOTTOM - 40, 13, 40, (72, 104, 122))
        self.box(x, WALL_BOTTOM - 40, 1, 40, (116, 150, 164))
        if is_open:
            self.box(x + 2, WALL_BOTTOM - 38, 11, 36, (22, 20, 36))
            self.box(x + 4, WALL_BOTTOM - 30, 6, 13, RED)
            self.box(x + 2, WALL_BOTTOM - 31, 11, 1, STEEL)
            return
        for y in (86, 89, 92):
            self.box(x + 3, y + 1, 7, 1, (40, 62, 80))
        self.text(x + 5, 97, number, CREAM)
        self.box(x + 10, 106, 1, 4, BRASS)

    def bench(self, x, w):
        self.frame(x, 121, w, 3, WOOD_LIGHT)
        for at in (x + 3, x + w - 5):
            self.frame(at, 125, 2, 6, STEEL_DARK)

    def mirror(self, x, w):
        self.frame(x, 82, w, 40, (96, 122, 150))
        for at in range(x + 8, x + w - 14, 30):
            for i in range(14):
                self.box(at + i, 112 - i * 2, 3, 2, (136, 162, 188))
        for at in range(x + w // 3, x + w - 4, w // 3):
            self.box(at, 82, 1, 40, INK)
        for dx, dy in ((0, 0), (-4, -5), (-8, -7), (5, -6), (9, -9), (3, 7), (6, 12), (-5, 6), (-9, 9)):  # a crack
            self.box(x + w - 22 + dx, 98 + dy, 3, 1, (220, 236, 246))

    def weights(self, x):
        """A rack of dumbbells, and a bar on a stand."""
        self.frame(x, 100, 54, 2, STEEL)
        self.frame(x, 112, 54, 2, STEEL)
        for at in (x, x + 52):
            self.box(at, 98, 2, 28, STEEL_DARK)
        for y, tall in ((94, 5), (105, 6)):
            for i, at in enumerate(range(x + 4, x + 46, 11)):
                self.frame(at, y, 2, tall, (52, 54, 74))
                self.frame(at + 6, y, 2, tall, (52, 54, 74))
                self.box(at + 2, y + 2, 4, 1, STEEL)

    def press(self, x):
        self.box(x + 8, 100, 2, 28, STEEL_DARK)
        self.box(x + 38, 100, 2, 28, STEEL_DARK)
        self.frame(x - 2, 103, 52, 2, (190, 196, 214))
        for at in (x - 1, x + 3, x + 42, x + 46):
            self.frame(at, 94, 3, 20, (46, 48, 68))
            self.box(at, 95, 1, 17, (90, 94, 120))
        self.frame(x + 13, 120, 23, 4, RED)
        self.box(x + 15, 125, 2, 7, STEEL_DARK)
        self.box(x + 32, 125, 2, 7, STEEL_DARK)

    def door(self, x, name, glass):
        """A door to one of the side rooms, with a light on behind the glass."""
        top = WALL_BOTTOM - 38
        self.frame(x - 2, top - 2, 25, 40, STEEL_DARK)
        self.box(x, top, 21, 38, (84, 104, 122))
        self.box(x, top, 1, 38, (126, 148, 164))
        self.frame(x + 4, top + 4, 13, 15, glass)
        self.shine.rectangle([x + 4 + MARGIN, top + 4 + MARGIN, x + 16 + MARGIN, top + 18 + MARGIN], fill=glass)
        for i in range(5):
            self.box(x + 6 + i, top + 16 - i * 2, 1, 2, CREAM)
        self.box(x + 4, top + 31, 13, 4, STEEL)
        self.box(x + 17, top + 22, 2, 4, BRASS)
        self.sign(x + 11 - (len(name) * 4 + 5) // 2, 56, name, glass)
        self.light(x + 10, top + 12, 40, tuple(c / 255 for c in glass), 0.6)

    def bin(self, x):
        self.frame(x, 112, 12, 14, STEEL_DARK)
        self.box(x, 112, 1, 14, STEEL)
        self.box(x, 119, 12, 1, STEEL)
        self.frame(x - 1, 109, 14, 3, STEEL)
        self.box(x + 2, 105, 5, 4, CREAM)  # crumpled paper
        self.box(x + 6, 106, 4, 3, (206, 196, 170))

    def doc_door(self, x):
        """The Doc's office. Something green is still glowing inside."""
        top = WALL_BOTTOM - 38
        self.frame(x - 2, top - 2, 25, 40, WOOD_DARK)
        self.box(x, top, 21, 38, WOOD)
        self.box(x + 3, top + 4, 15, 15, (70, 170, 90), True)
        self.text(x + 5, top + 9, "DOC", INK)
        self.box(x + 17, top + 24, 2, 3, BRASS)
        self.box(x + 2, WALL_BOTTOM - 1, 17, 1, SICK, True)
        self.light(x + 10, top + 14, 54, (0.25, 1.0, 0.4), 0.9)

    def cabinet(self, x):
        """Vials behind glass. Some are missing."""
        self.frame(x, 84, 34, 38, (208, 214, 222))
        self.box(x + 2, 86, 30, 24, (32, 52, 58))
        for y in (92, 100, 108):
            self.box(x + 2, y + 1, 30, 1, STEEL)
            for at in range(x + 4, x + 30, 4):
                if random.random() < 0.65:
                    self.box(at, y - 3, 2, 4, SICK, True)
                    self.box(at, y - 4, 2, 1, CREAM)
        self.box(x + 17, 86, 1, 24, (208, 214, 222))
        self.box(x + 15, 113, 4, 1, RED)
        self.box(x + 16, 112, 2, 3, RED)
        self.light(x + 17, 98, 40, (0.2, 0.9, 0.4), 0.7)

    def photo(self, x, y):
        """The old picture on the wall: three fighters and the Doc."""
        self.frame(x - 2, y - 2, 42, 28, BRASS)
        self.box(x, y, 38, 24, (186, 160, 120))
        self.box(x, y + 19, 38, 5, (120, 92, 72))
        for i, (at, shirt) in enumerate(((x + 4, (120, 64, 52)), (x + 12, (72, 70, 82)), (x + 20, (120, 64, 52)), (x + 29, (234, 226, 206)))):
            self.box(at, y + 5, 4, 4, (226, 196, 150))
            self.box(at, y + 4, 4, 2, (62, 44, 42))
            self.box(at - 1, y + 9, 6, 10, shirt)
        self.light(x + 19, y + 10, 34, (1.0, 0.8, 0.4), 0.7)

    def ring(self, x):
        """The ring he used to train in. The canvas is where the boss fight is."""
        self.box(x, WALL_BOTTOM - 1, 336, 28, (176, 172, 178))
        for _ in range(150):
            self.box(x + random.randint(2, 330), random.randint(126, 149), random.randint(2, 5), 1, (154, 148, 160))
        for at, y, w in ((x + 88, 138, 13), (x + 94, 141, 18), (x + 196, 132, 11), (x + 230, 145, 16)):  # old blood
            self.box(at, y, w, 2, (122, 46, 54))
        self.box(x, 151, 336, 3, (222, 218, 224))
        self.box(x, 154, 336, 46, (136, 34, 44))
        for at in range(x, x + 336, 8):
            self.box(at, 154, 2, 46, (110, 26, 38))
        # The near corner comes toward us, so the mat ends in a slant with a
        # rim and a shadow on the floor boards.
        for y in range(WALL_BOTTOM - 1, 200):
            out = min(y - WALL_BOTTOM + 1, 26) * 2 // 3
            self.box(x - out - 9, y, 9, 1, (58, 34, 34))
            if y < 154:
                self.box(x - out, y, out + 1, 1, (176, 172, 178))
                self.box(x - out, y, 4, 1, (222, 218, 224))
            else:
                self.box(x - out, y, out + 1, 1, (136, 34, 44))
            self.box(x - out - 2, y, 2, 1, INK)
        self.box(x - 17, 151, 18, 3, (222, 218, 224))
        for at in range(x - 16, x, 8):
            self.box(at, 154, 2, 46, (110, 26, 38))
        for y, colour in ((90, RED), (101, CREAM), (112, BLUE)):
            self.box(x + 12, y - 1, 290, 4, INK)
            self.box(x + 12, y, 290, 2, colour)
        # One rope has snapped.
        self.box(x + 196, 100, 52, 4, (48, 66, 70))
        for i in range(10):
            self.box(x + 194 + i // 2, 101 + i * 2, 2, 2, CREAM)
            self.box(x + 249 - i // 3, 101 + i * 2, 2, 2, CREAM)
        for at, colour in ((x + 8, RED), (x + 298, BLUE)):
            self.frame(at, 82, 8, 46, (150, 154, 176))
            self.frame(at - 2, 86, 12, 33, colour)
            self.box(at - 1, 86, 2, 33, tuple(min(255, c + 50) for c in colour))

    def bell(self, x, y):
        self.frame(x, y, 11, 13, WOOD)
        self.frame(x + 2, y + 3, 7, 6, BRASS)
        self.box(x + 3, y + 4, 2, 2, (255, 236, 170))

    def spot(self, x):
        self.frame(x - 9, 30, 18, 6, (120, 124, 150))
        self.box(x - 7, 36, 14, 2, (255, 250, 224), True)
        self.lamps.append((x, 36))


def size_x():
    return LENGTH + 2 * MARGIN


def gym():
    room = Gym(11)
    # 1. The entrance and the lockers.
    room.street_door(14)
    room.window(52)
    room.sign(128, 56, "IRON BELL GYM", (255, 206, 84))
    for i in range(9):
        room.locker(116 + i * 15, i in (3, 7), "1247012470"[i])
    room.bench(150, 62)
    room.poster(258, 66, CREAM, RED, "FIGHT", "NIGHT")
    room.door(304, "SHOWERS", (120, 210, 240))
    for x in (80, 196, 292):
        room.lamp(x)
    # 2. The training floor.
    room.mirror(330, 96)
    room.sign(346, 58, "TRAIN HARD", (255, 92, 92))
    for x in (452, 486):
        room.speed_bag(x)
    room.window(508)
    for x, patched in ((520, True), (556, False), (587, False)):
        room.heavy_bag(x, patched=patched)
    for x in (378, 470, 575):
        room.lamp(x)
    # 3. The weights.
    room.door(607, "JUICE", (255, 196, 96))
    room.poster(642, 64, (44, 54, 96), (255, 206, 84), "TITLE", "BOUT")
    room.weights(690)
    room.window(700)
    room.press(770)
    room.poster(836, 64, RED, CREAM, "GOLD", "NIGHT")
    room.weights(890)
    room.window(900)
    for x in (650, 744, 852, 930):
        room.lamp(x)
    # 4. The Doc's hall.
    room.bin(950)
    room.photo(972, 72)
    room.cabinet(1030)
    room.doc_door(1084)
    room.sign(1076, 56, "DOC IS IN", SICK)
    for x, colour, light in ((1140, RED, (236, 110, 100)),):  # the hooks of the gate hang next to it
        room.heavy_bag(x, colour, light)
    room.poster(RING + 96, 52, CREAM, BLUE, "LAST", "FIGHT")
    for x in (990, 1186):
        room.lamp(x)
    # 5. The ring.
    room.bell(RING + 152, 62)
    for x in (RING + 40, RING + 236):
        room.window(x)
    room.ring(RING)
    for x in (RING + 62, RING + 160, RING + 258):
        room.spot(x)
    return room


PLATES = [(70, 170, 120), (222, 214, 190), (230, 190, 70), (70, 120, 210), (150, 90, 190), (226, 120, 50)]


def shade(colour, by):
    return tuple(max(0, min(255, c + by)) for c in colour)


def plates():
    """One plate of iron and rubber per weight, lightest first. Heavy ones are bigger."""
    sheet = Image.new("RGBA", (20 * len(PLATES), 20))
    draw = ImageDraw.Draw(sheet)
    for i, colour in enumerate(PLATES):
        r = 6 + i // 2
        x, y = i * 20 + 10, 19 - r
        draw.ellipse((x - r, y - r, x + r, y + r), fill=INK)
        draw.ellipse((x - r + 1, y - r + 1, x + r - 1, y + r - 1), fill=shade(colour, -50))
        draw.ellipse((x - r + 1, y - r + 1, x + r - 2, y + r - 2), fill=colour)
        draw.arc((x - r + 2, y - r + 2, x + r - 2, y + r - 2), 180, 280, fill=shade(colour, 50))
        draw.ellipse((x - 4, y - 4, x + 4, y + 4), fill=(38, 34, 48))
    return sheet


def gate():
    """Steel bars between two posts, seen a little from the side. The bars are apart, so they can rise."""
    sheet = Image.new("RGBA", (64, 128))
    draw = ImageDraw.Draw(sheet)
    for x in range(2, 28, 6):  # bars
        draw.rectangle((x, 0, x + 3, 119), fill=INK)
        draw.rectangle((x + 1, 0, x + 1, 118), fill=(150, 156, 180))
        draw.rectangle((x + 2, 0, x + 2, 118), fill=(92, 96, 122))
        draw.polygon(((x, 119), (x + 3, 119), (x + 1, 124)), fill=(110, 114, 140))
    for y in (6, 44, 82, 110):
        draw.rectangle((0, y, 29, y + 5), fill=INK)
        draw.rectangle((0, y + 1, 29, y + 3), fill=(120, 126, 150))
        draw.rectangle((0, y + 1, 29, y + 1), fill=(176, 182, 204))
    for x in (34, 54):  # posts
        draw.rectangle((x, 0, x + 6, 127), fill=INK)
        draw.rectangle((x + 1, 0, x + 5, 126), fill=(74, 62, 84))
        draw.rectangle((x + 1, 0, x + 1, 126), fill=(122, 106, 130))
        for y in range(6, 126, 16):
            draw.point((x + 3, y), fill=(176, 160, 170))
    return sheet


def main():
    OUT.mkdir(exist_ok=True)
    gym().lit_picture().save(OUT / "gym.png")
    plates().save(OUT / "plates.png")
    gate().save(OUT / "gate.png")


if __name__ == "__main__":
    main()
