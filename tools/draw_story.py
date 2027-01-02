#!/usr/bin/env python3
"""Draws the pictures of the story: the title, the boxing ring, the fire academy, the
Chief before he turned, and the fire engine he arrives in.

Writes to assets/story. Change TITLE below to rename the game on the start screen.
Run it again after changing the hero's or the Chief's sheets. Needs Pillow and numpy.
"""
import random
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

from draw_street import FONT

ASSETS = Path(__file__).resolve().parent.parent / "assets"
OUT = ASSETS / "story"
TITLE = (("DUMPSTER", 6), ("FIRE", 9))

MARGIN = 16
WIDTH, HEIGHT = 320 + 2 * MARGIN, 212
GROUND = 142
INK = (14, 9, 26)
BLACK = (0, 0, 0, 255)
SKIN = (0xC9, 0xA1, 0x82, 255)
SHIRT = (0x2F, 0x58, 0x80, 255)
BOXER_CELL = 40
# The street signs' M is too narrow to read this big.
WIDE_M = ("10001", "11011", "10101", "10001", "10001")


def cell(sheet, row, column, size=32):
    return sheet.crop((column * size, row * size, (column + 1) * size, (row + 1) * size))


class Scene:
    """A background picture, with the lights that shine on it."""

    def __init__(self, night, seed):
        random.seed(seed)
        self.night = np.array(night)
        self.art = Image.new("RGB", (WIDTH, HEIGHT), INK)
        self.glow = Image.new("RGB", (WIDTH, HEIGHT))
        self.draw, self.shine = ImageDraw.Draw(self.art), ImageDraw.Draw(self.glow)
        self.cones, self.lights = [], []

    def box(self, x, y, w, h, colour, lit=False):
        corners = [x + MARGIN, y + MARGIN, x + MARGIN + w - 1, y + MARGIN + h - 1]
        self.draw.rectangle(corners, fill=colour)
        if lit:
            self.shine.rectangle(corners, fill=colour)

    def frame(self, x, y, w, h, colour):
        self.box(x - 1, y - 1, w + 2, h + 2, INK)
        self.box(x, y, w, h, colour)

    def text(self, x, y, words, colour, scale=1, lit=False):
        for i, letter in enumerate(words):
            for dot, filled in enumerate(FONT[letter]):
                if filled == "1":
                    self.box(x + (i * 4 + dot % 3) * scale, y + dot // 3 * scale, scale, scale, colour, lit)

    def picture(self):
        across, down = np.meshgrid(np.arange(WIDTH) - MARGIN, np.arange(HEIGHT) - MARGIN)
        level = np.ones((HEIGHT, WIDTH, 3)) * self.night
        for x, y, spread, colour in self.cones:
            cone = np.clip((10 + (down - y) * spread - np.abs(across - x)) / 24, 0, 1) * (down > y)
            level += (cone * cone * (3 - 2 * cone))[..., None] * np.array(colour)
        for x, y, radius, colour in self.lights:
            level += (np.clip(1 - np.hypot(across - x, down - y) / radius, 0, 1) ** 1.5)[..., None] * np.array(colour)
        art = np.asarray(self.art) * np.minimum(level, 1.5)
        halo = np.asarray(self.glow.filter(ImageFilter.GaussianBlur(4))).astype(float)
        return Image.fromarray(np.clip(art + halo * 0.5, 0, 255).astype("uint8"))


def ring():
    """Fight night: a crowd in the dark, and a ring under the lights."""
    scene = Scene((0.42, 0.4, 0.6), 3)
    scene.box(-16, -16, WIDTH, HEIGHT, (34, 24, 52))
    for x in range(-16, 336, 44):  # the roof
        scene.box(x, -16, 4, 60, (24, 17, 40))
    scene.box(-16, 14, WIDTH, 3, (58, 50, 84))
    for row, (top, colour) in enumerate(((66, (52, 38, 74)), (78, (70, 48, 86)), (91, (92, 60, 92)))):
        for x in range(-18 + row * 5, 336, 13):
            at, y = x + random.randint(-2, 2), top + random.randint(-2, 2)
            shirt = tuple(min(255, c + random.randint(-12, 22)) for c in colour)
            scene.box(at - 3, y + 7, 13, 26, shirt)
            scene.box(at, y, 7, 8, tuple(c * 5 // 4 for c in shirt))
            scene.box(at, y, 7, 2, (30, 20, 38))
            if random.random() < 0.16:  # an arm in the air
                scene.box(at + 9, y - 6, 2, 15, shirt)
    scene.frame(96, 24, 128, 21, (28, 22, 50))
    scene.text(117, 29, "FIGHT NIGHT"[:5], (255, 206, 84), 2, True)
    scene.text(165, 29, "NIGHT", (255, 92, 92), 2, True)
    scene.box(-16, 120, WIDTH, 3, INK)
    scene.box(-16, 123, WIDTH, 27, (196, 200, 214))  # the canvas
    for x in range(-16, 336, 2):
        if random.random() < 0.3:
            scene.box(x, random.randint(125, 148), 3, 1, (176, 180, 200))
    scene.box(-16, 150, WIDTH, 3, (240, 240, 250))
    scene.box(-16, 153, WIDTH, 46, (170, 36, 46))
    for x in range(-16, 336, 8):
        scene.box(x, 153, 2, 46, (140, 26, 40))
    scene.text(105, 160, "GOLDEN NIGHT"[:6], (255, 220, 130), 2)
    scene.text(160, 160, "NIGHT", (255, 220, 130), 2)
    for y, colour in ((88, (214, 52, 60)), (100, (236, 236, 244)), (112, (72, 112, 206))):
        scene.box(-16, y - 1, WIDTH, 4, INK)
        scene.box(-16, y, WIDTH, 2, colour)
    for x, colour in ((18, (214, 52, 60)), (294, (72, 112, 206))):
        scene.frame(x, 80, 8, 46, (150, 154, 176))
        scene.frame(x - 2, 84, 12, 33, colour)
        scene.box(x - 1, 84, 2, 33, tuple(min(255, c + 50) for c in colour))
    for x in (70, 160, 250):
        scene.frame(x - 9, 6, 18, 6, (120, 124, 150))
        scene.box(x - 7, 12, 14, 2, (255, 250, 224), True)
        scene.cones.append((x, 12, 0.5, (0.5, 0.48, 0.38)))
    return scene.picture()


def academy():
    """A training yard early in the morning."""
    scene = Scene((0.94, 0.92, 0.98), 5)
    for y in range(-16, 122):
        share = (y + 16) / 138
        scene.box(-16, y, WIDTH, 1, tuple(int(a + (b - a) * share) for a, b in zip((84, 132, 196), (252, 204, 158))))
    for x, y, w in ((30, 18, 46), (178, 10, 60), (262, 34, 40)):
        scene.box(x, y, w, 5, (236, 226, 232))
        scene.box(x + 8, y - 4, w - 20, 4, (246, 238, 240))
    for x in range(-16, 336):  # far hills
        tall = int(14 + 6 * np.sin(x / 31) + 4 * np.sin(x / 13))
        scene.box(x, 118 - tall, 1, tall, (122, 132, 158))
    # The building with the classrooms.
    scene.frame(-16, 62, 150, 58, (176, 76, 62))
    for y in range(66, 120, 5):
        for x in range(-16 + y % 2 * 5, 134, 10):
            scene.box(x, y, 9, 1, (150, 60, 54))
    scene.frame(-16, 56, 154, 7, (226, 214, 200))
    for x in (0, 28, 92, 116):
        scene.frame(x, 88, 14, 17, (150, 196, 226))
        scene.box(x + 6, 88, 1, 17, (230, 226, 214))
        scene.box(x, 88, 14, 2, (206, 232, 246))
    scene.frame(56, 84, 24, 36, (92, 56, 48))
    scene.box(67, 84, 2, 36, INK)
    scene.frame(8, 67, 104, 14, (36, 44, 74))
    scene.text(13, 69, "FIRE", (255, 120, 84), 2)
    scene.text(49, 69, "ACADEMY", (244, 236, 214), 2)
    # The tower where they train, black with old smoke.
    scene.frame(214, 16, 62, 104, (190, 176, 156))
    for y in range(20, 120, 6):
        scene.box(214, y, 62, 1, (168, 152, 136))
    for floor in range(4):
        y = 24 + floor * 25
        for x in (222, 252):
            scene.frame(x, y, 14, 16, (40, 32, 44))
            for up in range(7):
                scene.box(x + up // 2, y - 1 - up, 14 - up, 1, (112, 98, 96))
        scene.box(210, y + 20, 70, 2, (126, 114, 110))
    for y in range(22, 120, 5):  # a ladder against it
        scene.box(240, y, 9, 1, (214, 60, 52))
    for x in (239, 249):
        scene.box(x, 20, 1, 100, (214, 60, 52))
    scene.frame(160, 30, 2, 90, (206, 210, 222))  # the flag
    scene.box(162, 31, 28, 17, (40, 62, 128))
    scene.box(162, 37, 28, 4, (244, 222, 120))
    scene.box(188, 33, 3, 14, (30, 46, 104))
    for x in range(-16, 336, 14):  # a hedge
        scene.box(x, 113 + x % 3, 15, 9, (70, 116, 78))
        scene.box(x + 2, 113 + x % 3, 9, 2, (96, 146, 90))
    scene.box(-16, 120, WIDTH, 80, (132, 130, 142))
    scene.box(-16, 120, WIDTH, 2, (92, 90, 106))
    for _ in range(90):
        scene.box(random.randint(-16, 330), random.randint(123, 194), random.randint(1, 4), 1, random.choice([(118, 116, 130), (148, 146, 156)]))
    for x in range(-16, 336, 40):
        scene.box(x, 160, 24, 2, (236, 226, 190))
    for x in (292, 306):
        scene.box(x - 1, 129, 9, 2, INK)
        for up in range(8):
            scene.box(x + up // 3, 128 - up, 7 - up // 3 * 2, 1, (246, 240, 230) if up in (3, 4) else (240, 112, 44))
    return scene.picture()


# The frames a boxer needs: sheet, row, column, and where his gloves are.
BOXING = [
    ("new", 0, 0, ((22, 7), (14, 12))), ("new", 0, 1, ((25, 8), (14, 13))), ("new", 0, 2, ((28, 8), (14, 12))),
    ("new", 1, 1, ((21, 8), (14, 15))), ("new", 1, 2, ((28, 10),)), ("new", 1, 3, ((29, 10),)),
    ("new", 2, 1, ((21, 10), (14, 17))), ("new", 2, 2, ((25, 4),)), ("new", 2, 3, ((23, 3), (20, 12))),
    ("new", 5, 0, ((7, 14), (21, 13))), ("new", 6, 0, ((7, 14), (21, 13))), ("new", 6, 1, ((5, 20), (15, 11))),
    ("new", 6, 2, ((17, 28),)), ("new", 6, 3, ((16, 28),)), ("body", 2, 6, ((13, 4), (26, 4))),
]
LYING = ((6, 1), (6, 2), (6, 3))


def glove(image, x, y, colour):
    light = tuple(min(255, c + 60) for c in colour[:3]) + (255,)
    draw = ImageDraw.Draw(image)
    draw.rectangle([x - 2, y - 3, x + 2, y + 3], fill=BLACK)
    draw.rectangle([x - 3, y - 2, x + 3, y + 2], fill=BLACK)
    draw.rectangle([x - 2, y - 2, x + 2, y + 2], fill=colour)
    draw.point([(x - 1, y - 1), (x, y - 1)], fill=light)


# The rival's blond quiff, the same one he still has as a boss.
QUIFF = ("..####..", ".#LLHH#.", "#LHHHHH#", "#HHHHH#.", "#HH#....", ".##.....")
# Where it goes when he's falling or flat on his back, turned to the side.
QUIFF_DOWN = {11: (6, 7), 12: (3, 23), 13: (3, 24)}


def quiff(image, drawing, hair):
    light = tuple(min(255, c + 44) for c in hair[:3]) + (255,)
    colours = {"#": BLACK, "H": hair, "L": light}
    sheet = Image.new("RGBA", (8, 6))
    for y, line in enumerate(QUIFF):
        for x, mark in enumerate(line):
            if mark != ".":
                sheet.putpixel((x, y), colours[mark])
    if drawing in QUIFF_DOWN:
        image.alpha_composite(sheet.rotate(90, expand=True), QUIFF_DOWN[drawing])
        return
    data = image.load()
    top, left = next((y, x) for y in range(32) for x in range(20) if data[x, y] == BLACK and data[x + 2, y] == BLACK)
    image.alpha_composite(sheet, (left - 1, max(top - 1, 0)))


def belt(image, shorts):
    """A gold waistband along the top edge of his trunks."""
    data = image.load()
    rows = [y for y in range(32) if sum(data[x, y] == shorts for x in range(BOXER_CELL)) >= 4]
    if rows and rows[-1] - rows[0] >= 6:
        for x in range(BOXER_CELL):
            if data[x, rows[0]] == shorts:
                data[x, rows[0]] = (232, 190, 84, 255)


def boxer(sheets, hair, skin, shorts, gloves):
    row = Image.new("RGBA", (BOXER_CELL * len(BOXING), 32))
    for i, (sheet, line, column, hands) in enumerate(BOXING):
        body = cell(sheets[sheet], line, column)
        data = body.load()
        for y in range(32):
            for x in range(32):
                if data[x, y] == SHIRT:
                    far = x - 3 if (line, column) in LYING and sheet == "new" else y
                    data[x, y] = shorts if 16 <= far <= 23 else skin
                elif data[x, y] == SKIN:
                    data[x, y] = skin
        padded = Image.new("RGBA", (BOXER_CELL, 32))
        padded.alpha_composite(body, (4, 0))
        if hair:
            quiff(padded, i, hair)
            belt(padded, shorts)
        for x, y in hands:
            glove(padded, x + 4, y, gloves)
        row.alpha_composite(padded, (i * BOXER_CELL, 0))
    return row


def boxers(sheets):
    both = Image.new("RGBA", (BOXER_CELL * len(BOXING), 64))
    both.alpha_composite(boxer(sheets, None, SKIN, SHIRT, (206, 40, 44, 255)))
    both.alpha_composite(boxer(sheets, (226, 168, 62, 255), (0xA8, 0x78, 0x58, 255), (176, 38, 46, 255), (66, 92, 190, 255)), (0, 32))
    return both


def recruits(sheets):
    """Three classmates, standing like the hero."""
    looks = (((206, 160, 74, 255), (0xE0, 0xB8, 0x98, 255)), ((120, 62, 36, 255), (0x8A, 0x5E, 0x44, 255)), ((58, 40, 36, 255), (0xB8, 0x8C, 0x6A, 255)))
    row = Image.new("RGBA", (32 * len(looks), 32))
    for i, (hair, skin) in enumerate(looks):
        body = cell(sheets["body"], 0, 0)
        data = body.load()
        for y in range(32):
            for x in range(32):
                if data[x, y] == SKIN:
                    data[x, y] = skin
                elif data[x, y] == BLACK and y < 6 and all(data[x + a, y + b][3] for a, b in ((-1, 0), (1, 0), (0, -1))):
                    data[x, y] = hair
        row.alpha_composite(body, (i * 32, 0))
    return row


def human_chief():
    """The Chief's own drawings, standing and walking, with living skin, a grey mustache and a clean coat."""
    sheet = Image.open(ASSETS / "chief/chief.png").convert("RGBA").crop((0, 0, 96 * 6, 192))
    data = sheet.load()
    shade = (0xA6, 0x7E, 0x62, 255)
    swap = {(0x92, 0x98, 0x7C, 255): SKIN, (0x68, 0x6E, 0x5C, 255): shade}
    burnt = (0x38, 0x2E, 0x2A, 255)
    cloth = ((0x86, 0x66, 0x3A, 255), (0x5C, 0x48, 0x32, 255), (0x46, 0x36, 0x28, 255), (0x64, 0x4A, 0x2C, 255))
    eyes = []
    for y in range(sheet.height):
        for x in range(sheet.width):
            if data[x, y] == (0xFF, 0xD6, 0x40, 255):
                eyes.append((x, y))
            data[x, y] = swap.get(data[x, y], data[x, y])
    for _ in range(12):  # fill the burns in from their edges
        for y in range(1, sheet.height - 1):
            for x in range(1, sheet.width - 1):
                if data[x, y] == burnt:
                    near = [data[x + a, y + b] for a, b in ((-1, 0), (1, 0), (0, -1), (0, 1)) if data[x + a, y + b] in cloth]
                    if near:
                        data[x, y] = max(set(near), key=near.count)
    hair, hair_dark = (0xD6, 0xD2, 0xCA, 255), (0xA4, 0xA0, 0x9C, 255)
    seen = set()
    for x, y in eyes:
        if (x // 96, y // 96) in seen:
            continue
        seen.add((x // 96, y // 96))
        for b in range(0, 5):
            for a in range(-4, 6):
                if data[x + a, y + b] != BLACK or b == 1 and -2 <= a <= 2:
                    if data[x + a, y + b][3]:
                        data[x + a, y + b] = SKIN if a > -4 else shade
        data[x, y] = (255, 255, 255, 255)
        data[x + 1, y] = BLACK
        for a in range(-1, 3):  # his eyebrow
            data[x + a, y - 1] = hair_dark
        for a in range(-2, 4):  # and the mustache
            data[x + a, y + 2] = hair
        for a in range(-3, 4):
            if data[x + a, y + 3] != BLACK:
                data[x + a, y + 3] = hair if a > -2 else hair_dark
    return sheet


# What the Doc needs: standing, and the frames of a walk.
DOC_FRAMES = [(0, 0), (0, 0), (1, 6), (1, 7), (1, 8), (1, 9), (1, 10), (2, 0), (2, 1), (2, 2)]
COAT, COAT_SHADE = (232, 236, 244, 255), (176, 184, 206, 255)
POISON, POISON_LIGHT, POISON_DARK = (112, 220, 96, 255), (206, 255, 170, 255), (44, 138, 74, 255)


def doctor(sheets):
    """The Doc in a white coat: with his notes, holding out a vial, and walking."""
    row = Image.new("RGBA", (32 * len(DOC_FRAMES), 32))
    for i, (line, column) in enumerate(DOC_FRAMES):
        body = cell(sheets["body"], line, column)
        data = body.load()
        top = body.getbbox()[1]
        for y in range(32):
            for x in range(32):
                if data[x, y] == SHIRT:
                    shaded = x and data[x - 1, y] == BLACK
                    data[x, y] = (COAT_SHADE if shaded else COAT) if y - top < 21 else (62, 62, 88, 255)
                elif data[x, y] == BLACK and y - top < 5 and all(data[x + a, y + b][3] for a, b in ((-1, 0), (1, 0), (0, -1))):
                    data[x, y] = (150, 152, 166, 255)
        arms = [(x, y) for y in range(top + 7, 32) for x in range(32) if data[x, y] == SKIN]
        ends = (min(x for x, _ in arms), max(x for x, _ in arms))
        for x, y in arms:  # long sleeves, down to his hands
            if y < top + 15 if i < 2 else ends[0] + 2 < x < ends[1] - 2:
                data[x, y] = COAT_SHADE
        draw = ImageDraw.Draw(body)
        face = max((x for x in range(32) if data[x, top + 4] == SKIN), default=17)
        draw.line([face - 2, top + 3, face, top + 3], fill=(170, 236, 255, 255))  # glasses
        if i == 0:
            draw.rectangle([17, 12, 23, 20], fill=BLACK)
            draw.rectangle([18, 13, 22, 19], fill=(240, 228, 190, 255))
            for y in (14, 16, 18):
                draw.line([19, y, 21, y], fill=(120, 110, 120, 255))
            draw.rectangle([21, 16, 24, 19], fill=BLACK)  # the hand that holds them
            draw.rectangle([22, 17, 23, 18], fill=SKIN)
        elif i == 1:
            # The arm at his side goes away, because this is the same one, held out from the shoulder.
            draw.rectangle([20, 9, 31, 18], fill=(0, 0, 0, 0))
            draw.rectangle([19, 9, 27, 13], fill=BLACK)
            draw.rectangle([18, 10, 23, 12], fill=COAT)
            draw.line([19, 12, 23, 12], fill=COAT_SHADE)
            draw.rectangle([24, 10, 26, 12], fill=SKIN)
            draw.rectangle([23, 2, 26, 9], fill=BLACK)
            draw.rectangle([24, 4, 25, 9], fill=POISON)
            draw.rectangle([24, 3, 25, 3], fill=(236, 236, 244, 255))
        row.alpha_composite(body, (i * 32, 0))
    return row


def vial():
    """The Doc's "vitamins", close enough to read."""
    image = Image.new("RGBA", (50, 94))
    draw = ImageDraw.Draw(image)
    draw.rectangle([14, 0, 35, 13], fill=INK)
    draw.rectangle([15, 1, 34, 12], fill=(150, 156, 178, 255))
    draw.rectangle([15, 1, 34, 3], fill=(222, 226, 240, 255))
    for x in range(17, 34, 3):
        draw.line([x, 5, x, 11], fill=(104, 108, 136, 255))
    draw.rectangle([17, 13, 32, 20], fill=INK)
    draw.rectangle([18, 13, 31, 20], fill=(168, 206, 214, 255))
    draw.rounded_rectangle([1, 18, 48, 93], 6, fill=INK)
    draw.rounded_rectangle([2, 19, 47, 92], 5, fill=(150, 196, 208, 255))
    draw.rounded_rectangle([4, 30, 45, 90], 4, fill=POISON)
    draw.rectangle([4, 30, 45, 31], fill=POISON_LIGHT)
    draw.rectangle([40, 32, 45, 86], fill=POISON_DARK)
    for x, y, size in ((10, 83, 2), (18, 86, 1), (27, 82, 2), (35, 85, 1), (13, 36, 1), (31, 35, 2)):
        draw.rectangle([x, y, x + size, y + size], fill=POISON_LIGHT)
    draw.rectangle([2, 39, 47, 78], fill=INK)
    draw.rectangle([2, 40, 47, 77], fill=(244, 236, 214, 255))
    draw.rectangle([2, 40, 47, 42], fill=(206, 40, 44, 255))
    draw.rectangle([2, 75, 47, 77], fill=(206, 40, 44, 255))

    def words(x, y, text, scale, colour):
        for letter in text:
            if letter == "'":
                draw.rectangle([x, y, x + scale - 1, y + scale * 2 - 1], fill=colour)
                x += scale * 2
                continue
            for dot, filled in enumerate(FONT[letter]):
                if filled == "1":
                    left, up = x + dot % 3 * scale, y + dot // 3 * scale
                    draw.rectangle([left, up, left + scale - 1, up + scale - 1], fill=colour)
            x += scale * 4

    words(8, 46, "DOC'S", 2, INK + (255,))
    words(10, 60, "VITAMINS", 1, (168, 30, 40, 255))
    draw.line([8, 69, 20, 69], fill=(150, 140, 130, 255))
    draw.line([28, 69, 41, 69], fill=(150, 140, 130, 255))
    draw.rectangle([23, 67, 25, 73], fill=(206, 40, 44, 255))  # a red cross
    draw.rectangle([21, 69, 27, 71], fill=(206, 40, 44, 255))
    for up, down in ((25, 36), (81, 86)):  # light on the glass
        draw.rectangle([7, up, 8, down], fill=(240, 252, 255, 255))
    return image


ENGINE = (176, 76)
DOOR = (22, 38)


def fire_engine():
    """Dept 7's fire engine, driving right. Three drawings: whole, with the Chief's axe through the back
    door, and with the door gone. The fourth is that door by itself."""
    red, red_dark, red_light = (196, 40, 44, 255), (140, 24, 36, 255), (232, 84, 74, 255)
    steel, steel_dark, glass = (168, 176, 200, 255), (104, 110, 140, 255), (70, 96, 150, 255)
    white, gold, ink = (236, 232, 226, 255), (244, 200, 84, 255), INK + (255,)
    sheet = Image.new("RGBA", (ENGINE[0] * 4, ENGINE[1]))
    door_x, door_y = 102, 24

    def door(draw, x, y):
        draw.rectangle([x - 1, y - 1, x + DOOR[0], y + DOOR[1]], fill=ink)
        draw.rectangle([x, y, x + DOOR[0] - 1, y + DOOR[1] - 1], fill=red)
        draw.rectangle([x, y, x + DOOR[0] - 1, y], fill=red_light)
        draw.rectangle([x + 2, y + 3, x + DOOR[0] - 3, y + 14], fill=ink)
        draw.rectangle([x + 3, y + 4, x + DOOR[0] - 4, y + 13], fill=glass)
        draw.line([x + 5, y + 12, x + 11, y + 4], fill=(120, 150, 204, 255))
        draw.rectangle([x, y + 20, x + DOOR[0] - 1, y + 23], fill=white)
        draw.rectangle([x + 2, y + 27, x + 6, y + 28], fill=steel)

    for i in range(3):
        image = Image.new("RGBA", ENGINE)
        draw = ImageDraw.Draw(image)
        box = lambda x, y, w, h, c: draw.rectangle([x, y, x + w - 1, y + h - 1], fill=c)
        box(3, 19, 94, 46, ink)  # the back
        box(4, 20, 92, 44, red)
        box(4, 20, 92, 2, red_light)
        box(96, 15, 72, 50, ink)  # the cab
        box(97, 16, 68, 48, red)
        box(97, 16, 68, 2, red_light)
        box(4, 56, 164, 8, red_dark)
        box(4, 44, 161, 4, white)
        box(4, 45, 161, 1, gold)
        for x in (8, 34, 60):  # shutters full of tools
            box(x, 25, 23, 17, ink)
            box(x + 1, 26, 21, 15, steel)
            for y in range(28, 41, 3):
                box(x + 1, y, 21, 1, steel_dark)
        for x, letter in zip((36, 46, 56, 66), "FIRE"):
            for dot, filled in enumerate(FONT[letter]):
                if filled == "1":
                    box(x + dot % 3 * 2, 49 + dot // 3, 2, 1, white)
        box(0, 11, 92, 7, ink)  # the ladder on the roof
        box(1, 12, 90, 1, steel)
        box(1, 16, 90, 1, steel)
        for x in range(4, 90, 6):
            box(x, 12, 2, 5, steel)
        box(112, 10, 20, 6, ink)  # the lights
        box(113, 11, 9, 4, (240, 60, 60, 255))
        box(122, 11, 9, 4, (84, 140, 255, 255))
        # The windshield is broken, and the front is crushed from the crash.
        box(134, 21, 30, 17, ink)
        box(135, 22, 28, 15, glass)
        for a, b in ((136, 24), (141, 33), (149, 23), (156, 35), (161, 27)):
            draw.line([150, 29, a, b], fill=(206, 222, 246, 255))
        box(165, 38, 4, 26, ink)
        box(164, 40, 4, 22, steel_dark)
        box(160, 50, 6, 5, gold)
        for x in range(1, 170, 9):
            box(x, 63, 6, 2, steel_dark)
        box(0, 63, 172, 2, ink)
        for x in (26, 68, 146):
            draw.ellipse([x - 11, 53, x + 11, 75], fill=ink)
            draw.ellipse([x - 9, 55, x + 9, 73], fill=(38, 34, 50, 255))
            draw.ellipse([x - 5, 59, x + 5, 69], fill=steel_dark)
            draw.ellipse([x - 2, 62, x + 2, 66], fill=white)
        for x, letter in ((137, "7"),):
            for dot, filled in enumerate(FONT[letter]):
                if filled == "1":
                    box(x + dot % 3 * 2, 49 + dot // 3 * 2 - 9 + 1, 2, 2, gold)
        door(draw, door_x, door_y)
        if i == 1:
            draw.polygon([(106, 38), (112, 34), (119, 40), (116, 50), (108, 48)], fill=ink)
            draw.polygon([(109, 40), (113, 37), (117, 41), (114, 47)], fill=(255, 140, 50, 255))
        if i == 2:
            box(door_x - 1, door_y - 1, DOOR[0] + 2, DOOR[1] + 2, ink)
            box(door_x + 1, door_y + 1, DOOR[0] - 2, DOOR[1] - 2, (58, 22, 34, 255))
            box(door_x + 1, door_y + 26, DOOR[0] - 2, 11, (122, 48, 34, 255))
            box(door_x + 3, door_y + 31, DOOR[0] - 6, 6, (214, 100, 44, 255))
        # Soot, and light from the street on the roof.
        sheet.alpha_composite(image, (i * ENGINE[0], 0))
    door(ImageDraw.Draw(sheet), ENGINE[0] * 3 + 1, 1)
    dim = Image.new("RGBA", sheet.size)
    for x in range(ENGINE[0] * 3):
        for y in range(ENGINE[1]):
            if sheet.getpixel((x, y))[3]:
                dim.putpixel((x, y), (20, 10, 44, int(30 + 70 * y / ENGINE[1])))
    sheet.alpha_composite(dim)
    return sheet


def dumpster():
    image = Image.new("RGBA", (56, 34))
    draw = ImageDraw.Draw(image)
    green, dark, light = (46, 106, 84, 255), (30, 72, 64, 255), (84, 150, 112, 255)
    ink = INK + (255,)
    draw.polygon([(3, 6), (52, 6), (48, 30), (7, 30)], fill=ink)
    draw.polygon([(5, 8), (50, 8), (47, 28), (8, 28)], fill=green)
    draw.rectangle([2, 5, 53, 9], fill=ink)
    draw.rectangle([3, 6, 52, 8], fill=light)
    for x in range(12, 46, 8):
        draw.rectangle([x, 11, x + 2, 27], fill=dark)
    draw.rectangle([6, 2, 20, 5], fill=ink)
    draw.rectangle([7, 3, 19, 4], fill=dark)
    for x in (12, 40):
        draw.ellipse([x - 1, 28, x + 4, 33], fill=ink)
    return image


def title():
    """Big letters, hot at the bottom and burnt at the top."""
    def rows(letter):
        return WIDE_M if letter == "M" else [FONT[letter][i * 3:i * 3 + 3] for i in range(5)]

    def width(words, scale):
        return (sum(len(rows(letter)[0]) + 1 for letter in words) - 1) * scale

    scale_sum = sum(5 * scale + 6 for _, scale in TITLE)
    wide = max(width(*line) for line in TITLE) + 14
    image = Image.new("RGBA", (wide, scale_sum + 8))
    y = 5
    for words, scale in TITLE:
        line = Image.new("L", image.size)
        draw = ImageDraw.Draw(line)
        x = (wide - width(words, scale)) // 2
        for letter in words:
            for down, row in enumerate(rows(letter)):
                for across, filled in enumerate(row):
                    if filled == "1":
                        a, b = x + across * scale, y + down * scale
                        draw.rectangle([a, b, a + scale - 1, b + scale - 1], fill=255)
            x += (len(rows(letter)[0]) + 1) * scale
        edge = line.filter(ImageFilter.MaxFilter(5))
        drop = Image.new("L", image.size)
        drop.paste(edge, (0, 3))
        image.paste(INK + (255,), mask=drop)
        image.paste(INK + (255,), mask=edge)
        tall = 5 * scale
        mask = line.load()
        for b in range(y, y + tall):
            share = (b - y) / tall
            band = int(share * 6) / 5
            colour = tuple(int(p + (q - p) * band) for p, q in zip((255, 236, 140), (226, 52, 36)))
            for a in range(wide):
                if mask[a, b]:
                    top = b == y or not mask[a, b - 1]
                    image.putpixel((a, b), (255, 250, 214, 255) if top else colour + (255,))
        y += tall + 6
    return image


def main():
    OUT.mkdir(exist_ok=True)
    sheets = {"new": Image.open(ASSETS / "hero/hero_moves.png").convert("RGBA"),
              "body": Image.open(ASSETS / "Don's sprite animation/Player_Concept_3.png").convert("RGBA")}
    ring().save(OUT / "ring.png")
    academy().save(OUT / "academy.png")
    boxers(sheets).save(OUT / "boxers.png")
    recruits(sheets).save(OUT / "recruits.png")
    doctor(sheets).save(OUT / "doctor.png")
    vial().save(OUT / "vial.png")
    human_chief().save(OUT / "human_chief.png")
    fire_engine().save(OUT / "fire_engine.png")
    dumpster().save(OUT / "dumpster.png")
    title().save(OUT / "title.png")


if __name__ == "__main__":
    main()
