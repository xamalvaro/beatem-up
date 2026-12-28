#!/usr/bin/env python3
"""Draws the night street from the city tiles.

Writes assets/street/street.png (buildings, sidewalk and road, already lit) and
assets/street/skyline.png (the far city, which scrolls slower), and
assets/street/flames.png (one row of animation frames). Run it again
after changing the layout below. Needs Pillow and numpy.
"""
import random
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
TILES = Image.open(ROOT / "assets/CITY_TILES/CITY-TILES-.png").convert("RGBA")
OUT = ROOT / "assets/street"

# Street coordinates run from -MARGIN, so the picture covers screen shake.
MARGIN = 16
LENGTH = 1280
WIDTH, HEIGHT = LENGTH + 2 * MARGIN, 212
WALL_BOTTOM = 116
CURB = 148
SKYLINE_WIDTH = 640

BROWN, RED, GREEN, ORANGE = range(4)
TRIM = [(196, 112, 74), (232, 52, 60), (48, 152, 84), (244, 172, 78)]
INK = (14, 9, 26)
NIGHT = np.array([0.36, 0.37, 0.58])
WARM, FIRE = (1.0, 0.86, 0.6), (1.0, 0.5, 0.16)
PINK, CYAN, LIME, GOLD = (255, 92, 168), (92, 226, 255), (140, 255, 130), (255, 206, 84)

FONT = {
    "A": "010101111101101", "B": "110101110101110", "C": "011100100100011", "D": "110101101101110",
    "E": "111100110100111", "F": "111100110100100", "G": "011100101101011", "H": "101101111101101",
    "I": "111010010010111", "L": "100100100100111", "M": "101111111101101", "N": "110101101101101",
    "O": "010101101101010", "P": "110101110100100", "R": "110101110101101", "S": "011100010001110",
    "T": "111010010010010", "U": "101101101101111", "V": "101101101101010", "W": "101101111111101",
    "X": "101101010101101", "Y": "101101010010010", "Z": "111001010100111", "K": "101101110101101",
    "0": "111101101101111", "1": "010110010010111", "2": "110001010100111", "4": "101101111001001",
    "7": "111001010010010", "!": "010010010000010", "+": "000010111010000", " ": "000000000000000",
}

random.seed(7)
street = Image.new("RGBA", (WIDTH, HEIGHT))
draw = ImageDraw.Draw(street)
glow = Image.new("RGBA", (WIDTH, HEIGHT))
shine = ImageDraw.Draw(glow)
lights = []  # (x, y, radius, colour, strength)
lamps = []


def box(x, y, w, h, colour, on=None):
    if w > 0 and h > 0:
        (on or draw).rectangle([x + MARGIN, y + MARGIN, x + MARGIN + w - 1, y + MARGIN + h - 1], fill=colour)


def tile(x, y, source):
    left, top, w, h = source
    piece = TILES.crop((left, top, left + w, top + h))
    street.alpha_composite(piece, (x + MARGIN, y + MARGIN))


def text(x, y, words, colour, scale=1, on=None, down=False):
    for i, letter in enumerate(words):
        at_x, at_y = (x, y + i * 6 * scale) if down else (x + i * 4 * scale, y)
        for dot, filled in enumerate(FONT[letter]):
            if filled == "1":
                box(at_x + dot % 3 * scale, at_y + dot // 3 * scale, scale, scale, colour, on)


def neon(x, y, words, colour, scale=2, down=False):
    """A lit sign on a dark board, with light spilling on the wall."""
    long, thick = len(words) * (6 if down else 4) * scale, (3 if down else 5) * scale
    w, h = (thick, long) if down else (long - scale, thick)
    box(x - 4, y - 4, w + 8, h + 8 - (scale if down else 0), INK)
    box(x - 3, y - 3, w + 6, h + 6 - (scale if down else 0), (30, 22, 46))
    text(x, y, words, colour, scale, shine, down)
    lights.append((x + w / 2, y + h / 2, 34 + max(w, h) * 0.5, tuple(c / 255 for c in colour), 0.8))


def bricks(x, w, top, colour):
    source_y = 128 + 52
    for left in range(0, w, 48):
        for y in range(WALL_BOTTOM - 28, top - 28, -28):
            cut = max(top - y, 0)
            tile(x + left, y + cut, (colour * 48, source_y + cut, min(48, w - left), 28 - cut))
    box(x, top, w, 3, TRIM[colour])
    box(x, top + 3, w, 1, INK)
    box(x, top, 1, WALL_BOTTOM - top, INK)
    box(x + w - 1, top, 1, WALL_BOTTOM - top, INK)


def window(x, y, w, h, colour, kind="dark"):
    box(x - 2, y - 2, w + 4, h + 4, TRIM[colour])
    box(x - 3, y + h + 1, w + 6, 2, TRIM[colour])
    box(x - 1, y - 1, w + 2, h + 2, INK)
    box(x, y, w, h, (26, 22, 40))
    if kind == "dark":
        for i in range(3):
            box(x + 2 + i, y + h // 2 - i, 1, 2, (52, 52, 84))
    elif kind in ("lit", "shape"):
        box(x, y, w, h, (255, 196, 96, 215), shine)
        if kind == "shape":
            middle = x + w // 2
            box(middle - 2, y + h - 11, 4, 4, INK, shine)
            box(middle - 4, y + h - 7, 8, 7, INK, shine)
            box(middle + 4, y + h - 7, 3, 2, INK, shine)
        box(x + w // 2, y, 1, h, INK, shine)
        box(x, y + h // 2, w, 1, INK, shine)
        lights.append((x + w / 2, y + h / 2, 30, WARM, 0.45))
    elif kind == "boards":
        for i, at in enumerate(range(1, h - 2, 5)):
            box(x - 2 + i % 2, y + at, w + 3, 3, (116, 78, 52))
            box(x - 2 + i % 2, y + at + 2, w + 3, 1, (70, 44, 34))
    elif kind == "fire":
        for i in range(h):
            box(x, y + i, w, 1, (90 + 130 * i // h, 26 + 50 * i // h, 24, 255), shine)
        box(x - 2, y - 14, w + 4, 12, (18, 12, 18, 150))
        lights.append((x + w / 2, y + h / 2, 52, FIRE, 1.1))
    if kind == "dark" and random.random() < 0.35:
        box(x + 2, y + h - 5, 9, 6, (120, 126, 150))
        box(x + 3, y + h - 4, 7, 1, (70, 74, 100))
        box(x + 3, y + h - 2, 7, 1, (70, 74, 100))


def upper_windows(x, w, y, colour, kinds, h=17):
    gap = w / len(kinds)
    for i, kind in enumerate(kinds):
        window(round(x + gap * (i + 0.5)) - 7, y, 14, h, colour, kind)


def awning(x, w, y, first, second):
    for i in range(0, w, 6):
        colour = first if i // 6 % 2 == 0 else second
        box(x + i, y, min(6, w - i), 7, colour)
        box(x + i + 1, y + 7, min(4, w - i - 1), 2, colour)
    box(x, y, w, 1, INK)
    box(x, y + 9, w, 1, (0, 0, 0, 90))


def shop_glass(x, y, w, h, lit, broken=False):
    box(x - 2, y - 2, w + 4, h + 4, (52, 48, 78))
    box(x, y, w, h, (18, 16, 32))
    if lit:
        box(x, y, w, h, (255, 190, 104, 170), shine)
        box(x, y + h - 8, w, 8, (96, 52, 44, 255), shine)
        for i in range(x + 5, x + w - 6, 13):
            box(i, y + h - 13, 6, 5, random.choice([(210, 70, 60), (90, 170, 120), (240, 220, 160)]), shine)
        lights.append((x + w / 2, y + h, 46, WARM, 0.6))
    else:
        for i in range(4, w - 6, 17):
            for step in range(6):
                box(x + i + step, y + h - 6 - step * 2, 1, 2, (60, 62, 96))
    if broken:
        for i in range(0, w, 5):
            tall = random.randint(2, 9)
            box(x + i, y + h - tall, 2, tall, (150, 176, 206))
            box(x + i + 1, y, 2, random.randint(1, 7), (150, 176, 206))
    for i in range(x + w // 3, x + w - 4, w // 3):
        box(i, y, 1, h, (52, 48, 78))


def door(x, y=88):
    tile(x, y, (176, 4, 16, 28))


def shutter(x, y, w, h, scrawl="", colour=PINK):
    box(x - 1, y - 1, w + 2, h + 1, INK)
    for i in range(0, h, 3):
        box(x, y + i, w, 2, (92, 96, 124))
        box(x, y + i + 2, w, 1, (58, 60, 88))
    text(x + 4, y + h // 2 - 4, scrawl, colour, 2)


def fire_escape(x, w, levels):
    metal = (38, 34, 56)
    for i, y in enumerate(levels):
        box(x, y, w, 2, metal)
        box(x, y - 8, w, 1, metal)
        for rail in range(0, w + 1, 4):
            box(x + rail, y - 8, 1, 8, metal)
        if i + 1 < len(levels):
            run = levels[i + 1] - y
            for step in range(run):
                box(x + 4 + (step if i % 2 == 0 else run - step), y + step, 3, 1, metal)


def lamp(x):
    pole = (44, 44, 72)
    box(x - 13, 42, 2, 78, pole)
    box(x - 15, 116, 6, 4, pole)
    box(x - 13, 40, 14, 2, pole)
    box(x - 5, 42, 12, 3, (64, 64, 98))
    box(x - 4, 45, 10, 2, (255, 236, 190), shine)
    lamps.append(x)


def trash(x, y=119, bags=2):
    for i in range(bags):
        tile(x + i * 11, y - (i % 2), (145, 3, 15, 13))


def barrier(x, y=121):
    for i in range(0, 34, 6):
        box(x + i, y, 6, 5, (236, 232, 226) if i // 6 % 2 else (226, 84, 40))
    box(x, y + 5, 34, 1, INK)
    box(x + 4, y + 5, 3, 9, (74, 74, 104))
    box(x + 27, y + 5, 3, 9, (74, 74, 104))


def fence(x, w):
    for i in range(0, w, 4):
        for y in range(78, WALL_BOTTOM, 4):
            box(x + i + (y // 4 % 2) * 2, y, 1, 2, (96, 104, 140))
    box(x, 76, w, 2, (110, 118, 152))
    for i in range(0, w + 1, w // 2):
        box(x + min(i, w - 2), 72, 2, 44, (84, 90, 124))


def alley(x, w):
    box(x, 90, w, WALL_BOTTOM - 90, (30, 26, 48))
    fence(x, w)


def puddle(x, y, w, colour):
    box(x + 2, y, w - 4, 1, colour)
    box(x, y + 1, w, 2, colour)
    box(x + 3, y + 3, w - 8, 1, colour)


def far_city():
    """Sky, moon and a skyline with a fire somewhere behind it."""
    ramp = np.linspace(0, 1, HEIGHT)[:, None]
    top, low = np.array([12, 9, 32]), np.array([92, 42, 74])
    sky = (top + (low - top) * np.clip(ramp * 1.7, 0, 1) ** 1.6)[:, None, :].repeat(SKYLINE_WIDTH, 1).reshape(HEIGHT, SKYLINE_WIDTH, 3)
    across, down = np.meshgrid(np.arange(SKYLINE_WIDTH), np.arange(HEIGHT))
    for fire_x in (190, 505):
        near = np.exp(-(((across - fire_x) / 90.0) ** 2 + ((down - 110) / 50.0) ** 2))
        sky += near[..., None] * np.array([150, 62, 10])
    image = Image.fromarray(np.clip(sky, 0, 255).astype("uint8")).convert("RGBA")
    pen = ImageDraw.Draw(image)
    for _ in range(90):
        at = (random.randrange(SKYLINE_WIDTH), random.randrange(70))
        pen.point(at, fill=random.choice([(190, 196, 236), (120, 122, 176), (240, 236, 220)]))
    pen.ellipse([92, 22, 116, 46], fill=(236, 230, 206))
    pen.ellipse([99, 28, 103, 32], fill=(208, 200, 180))
    pen.ellipse([106, 35, 112, 41], fill=(212, 204, 184))
    for shade, low_top, high_top, wide in [((44, 28, 62), 44, 84, (18, 34)), ((25, 18, 44), 66, 104, (22, 44))]:
        x = 0
        while x < SKYLINE_WIDTH:
            w, y = random.randint(*wide), random.randint(low_top, high_top)
            pen.rectangle([x, y, x + w, HEIGHT], fill=shade)
            if random.random() < 0.4:
                pen.rectangle([x + w // 2, y - 9, x + w // 2, y], fill=shade)
            for window_x in range(x + 3, x + w - 2, 5):
                for window_y in range(y + 4, HEIGHT - 70, 7):
                    if random.random() < 0.2:
                        pen.rectangle([window_x, window_y, window_x + 1, window_y + 2], fill=(196, 138, 84) if shade[0] > 30 else (240, 184, 98))
            x += w + random.choice([0, 0, 3])
    return image


def flames(frames=8, w=16, h=24):
    """Tongues of fire that loop. Each frame is w by h."""
    sheet = Image.new("RGBA", (frames * w, h))
    pen = ImageDraw.Draw(sheet)
    bands = [(1.0, (206, 52, 24)), (0.74, (255, 124, 30)), (0.46, (255, 206, 84)), (0.2, (255, 246, 200))]
    waves = [(random.uniform(0, 6.3), random.choice([1, 2]), random.uniform(1.5, 3.5)) for _ in range(w)]
    for frame in range(frames):
        turn = frame / frames * 2 * np.pi
        for x in range(w):
            phase, speed, size = waves[x // 2 * 2]
            middle = 1 - abs(x - (w - 1) / 2) / (w / 2)
            tall = h * (0.3 + 0.5 * middle) + size * np.sin(phase + speed * turn)
            for share, colour in bands:
                top = int(round(h - max(tall * share, 1)))
                pen.line([frame * w + x, top, frame * w + x, h - 1], fill=colour)
    return sheet


def firehouse(x, w):
    bricks(x, w, 18, RED)
    box(x + 6, 24, w - 12, 13, (232, 226, 214))
    box(x + 7, 25, w - 14, 11, (150, 26, 38))
    text(x + 22, 26, "FIRE DEPT 7", (255, 236, 200), 2, shine)
    box(x + 14, 48, 70, 68, INK)
    for i in range(5):
        box(x + 16, 50 + i * 13, 66, 12, (196, 44, 48))
        box(x + 16, 61 + i * 13, 66, 1, (118, 22, 36))
    for i in range(4):
        box(x + 21 + i * 15, 65, 10, 7, (255, 206, 120, 230), shine)
    door(x + 104)
    window(x + 105, 58, 14, 17, RED, "lit")
    box(x + 92, 52, 6, 4, (255, 70, 60), shine)
    lights.append((x + 95, 54, 40, (1.0, 0.2, 0.2), 0.8))
    lights.append((x + 72, 32, 70, WARM, 0.5))


def pizza(x, w):
    bricks(x, w, 4, GREEN)
    upper_windows(x, w, 14, GREEN, ["dark", "shape", "lit"])
    neon(x + 30, 44, "PIZZA", PINK)
    awning(x + 6, w - 12, 60, (206, 52, 56), (238, 230, 214))
    shop_glass(x + 10, 73, 48, 30, True)
    door(x + 70)


def hotel(x, w):
    bricks(x, w, -16, BROWN)
    upper_windows(x + 28, w - 28, -4, BROWN, ["lit", "dark", "shape", "dark"])
    upper_windows(x + 28, w - 28, 28, BROWN, ["dark", "boards", "lit", "dark"])
    neon(x + 12, 4, "HOTEL", CYAN, 2, True)
    box(x + 44, 60, 60, 6, (84, 60, 110))
    box(x + 44, 66, 60, 1, INK)
    box(x + 50, 67, 48, 49, INK)
    box(x + 53, 70, 20, 46, (255, 186, 92, 200), shine)
    box(x + 75, 70, 20, 46, (255, 186, 92, 200), shine)
    box(x + 70, 92, 1, 5, INK, shine)
    box(x + 77, 92, 1, 5, INK, shine)
    lights.append((x + 74, 104, 60, WARM, 0.9))
    window(x + 118, 76, 14, 20, BROWN, "dark")
    window(x + 14, 80, 14, 18, BROWN, "boards")


def laundry(x, w):
    bricks(x, w, 34, RED)
    for leg in (62, 78):
        box(x + leg, 20, 2, 14, (40, 30, 48))
    box(x + 58, 0, 26, 21, (92, 60, 58))
    for plank in range(0, 26, 4):
        box(x + 58 + plank, 0, 1, 21, (58, 38, 44))
    box(x + 62, -5, 18, 5, (70, 46, 50))
    neon(x + 28, 42, "WASH 24", LIME)
    shutter(x + 10, 66, 50, 50, "RUN!", (255, 214, 70))
    door(x + 70)


def pharmacy(x, w):
    bricks(x, w, 8, GREEN)
    upper_windows(x, w, 16, GREEN, ["boards", "dark", "dark"])
    box(x + 6, 46, w - 12, 13, (226, 232, 226))
    text(x + 28, 48, "DRUGS", (24, 130, 74), 2)
    text(x + 12, 48, "+", (220, 50, 50), 3)
    shop_glass(x + 8, 66, 56, 36, False, True)
    box(x + 68, 84, 20, 32, INK)
    box(x + 71, 88, 3, 28, (68, 66, 98))


def cinema(x, w):
    bricks(x, w, 0, ORANGE)
    upper_windows(x, w, 8, ORANGE, ["dark", "dark", "lit", "dark"], 14)
    box(x + 10, 34, w - 20, 26, INK)
    box(x + 12, 36, w - 24, 22, (255, 236, 196), shine)
    text(x + 27, 37, "NIGHT OF", (170, 34, 44), 1, shine)
    text(x + 24, 45, "THE DEAD", (28, 20, 40), 2, shine)
    text(x + 98, 38, "12 AM", (28, 20, 40), 1, shine)
    for i in range(0, w - 20, 5):
        box(x + 11 + i, 34, 2, 2, GOLD if i % 2 else (255, 246, 210), shine)
        box(x + 11 + i, 58, 2, 2, GOLD if i % 2 else (255, 246, 210), shine)
    lights.append((x + w / 2, 62, 92, (1.0, 0.84, 0.56), 1.1))
    for i, colour in enumerate([(64, 96, 150), (150, 52, 62)]):
        at = x + 10 + i * 24
        box(at, 74, 18, 26, (212, 190, 140))
        box(at + 2, 76, 14, 22, colour)
        box(at + 6, 81, 6, 7, (222, 210, 170))
    box(x + 62, 68, 54, 48, INK)
    for i in range(3):
        box(x + 64 + i * 17, 72, 15, 44, (122, 30, 44))
        box(x + 67 + i * 17, 76, 9, 18, (255, 180, 100, 150), shine)


def bar(x, w):
    bricks(x, w, 24, BROWN)
    neon(x + 34, 34, "BAR", GOLD, 3)
    shop_glass(x + 8, 64, 42, 28, True)
    box(x + 14, 70, 9, 12, LIME, shine)
    box(x + 30, 70, 14, 5, PINK, shine)
    door(x + 62)


def burning_flats(x, w):
    bricks(x, w, -16, RED)
    upper_windows(x, w, -6, RED, ["fire", "dark", "fire", "fire"])
    upper_windows(x, w, 28, RED, ["dark", "fire", "boards", "fire"])
    fire_escape(x + 34, 62, [22, 56])
    window(x + 14, 72, 22, 24, RED, "boards")
    window(x + 104, 72, 22, 24, RED, "fire")
    box(x + 58, 78, 26, 38, INK)
    for i in range(36):
        box(x + 60, 80 + i, 22, 1, (70 + 130 * i // 36, 22 + 46 * i // 36, 24, 255), shine)
    box(x + 54, 76, 34, 3, (60, 40, 44))
    lights.append((x + 71, 104, 60, FIRE, 0.9))


def market(x, w):
    bricks(x, w, 38, GREEN)
    box(x + 2, 30, w - 4, 9, (176, 186, 210))
    box(x + 2, 34, w - 4, 2, (214, 60, 70))
    neon(x + 24, 46, "MARKET", CYAN)
    shop_glass(x + 6, 68, 62, 28, True)
    door(x + 74)


def hospital(x, w):
    bricks(x, w, -16, ORANGE)
    upper_windows(x, w, -6, ORANGE, ["dark", "lit", "dark", "shape"])
    box(x + 8, 24, w - 16, 14, (232, 236, 240))
    text(x + 26, 26, "HOSPITAL", (190, 36, 48), 2)
    lights.append((x + w / 2, 32, 70, (0.9, 0.95, 1.0), 0.8))
    box(x + 24, 52, 72, 64, INK)
    box(x + 28, 56, 31, 60, (170, 214, 226, 150), shine)
    box(x + 61, 56, 31, 60, (170, 214, 226, 150), shine)
    for i in range(3):
        box(x + 22, 66 + i * 16, 76, 4, (116, 78, 52), shine)
    lights.append((x + 60, 104, 60, (0.7, 0.9, 1.0), 0.7))


def ground():
    for x in range(-MARGIN, LENGTH + MARGIN, 48):
        tile(x, WALL_BOTTOM, (0, 96, min(48, LENGTH + MARGIN - x), 32))
    box(-MARGIN, WALL_BOTTOM, WIDTH, 2, (20, 14, 34))
    for _ in range(46):
        x, y = random.randrange(LENGTH), random.randint(122, 143)
        for _ in range(random.randint(3, 8)):
            box(x, y, 1, 1, (62, 70, 104))
            x, y = x + random.choice([0, 1, 1]), min(y + random.choice([0, 1]), 145)
    for _ in range(60):
        x, y = random.randrange(LENGTH), random.randint(120, 144)
        box(x, y, random.choice([2, 3, 4]), 2, random.choice([(208, 204, 192), (166, 160, 150), (134, 92, 62), (88, 120, 104)]))
    box(-MARGIN, 145, WIDTH, 3, (128, 138, 170))
    box(-MARGIN, CURB - 1, WIDTH, 2, (20, 18, 40))
    for x in range(-32, LENGTH + 32, 32):
        for y in (149, 165, 181):
            tile(max(x, -MARGIN), y, (64, 48, min(32, LENGTH + MARGIN - x), 16)) if x < LENGTH + MARGIN and x >= -MARGIN else None
        box(x + 4, 168, 14, 3, (255, 160, 24))
    for x in (470, 690, 1140):
        for stripe in range(4):
            box(x, 152 + stripe * 8, 44, 4, (228, 230, 240))
    for x in (250, 610, 900):
        box(x, 157, 20, 5, (24, 22, 44))
        for i in range(0, 18, 3):
            box(x + 1 + i, 158, 1, 3, (70, 72, 104))
    for x, w, colour in [(150, 44, (120, 60, 110)), (300, 38, (62, 116, 150)), (540, 30, (56, 66, 116)), (745, 50, (164, 124, 84)), (960, 34, (62, 116, 150)), (1096, 46, (170, 84, 44))]:
        puddle(x, 153, w, colour)
        puddle(x + 6, 140, w // 2, colour)


def props():
    for x in (139, 240, 419, 615, 799, 943, 1040, 1186):
        lamp(x)
    for x in (142, 498, 868):
        tile(x, 122, (178, 32, 12, 14))
    tile(222, 100, (144, 22, 32, 18))
    trash(206, 118, 2)
    trash(598, 118, 3)
    tile(612, 100, (144, 22, 32, 18))
    trash(1146, 118, 2)
    for x in (1034, 1166):
        barrier(x)
    for x in (560, 575, 1062):
        tile(x, 121, (160, 0, 16, 14))
    for x in (388, 988):
        box(x, 108, 11, 17, (58, 92, 170))
        box(x + 1, 109, 9, 5, (150, 190, 236))
        box(x + 1, 116, 9, 1, (30, 48, 104))
    box(894, 104, 13, 15, (92, 62, 54))
    box(893, 108, 15, 1, (52, 34, 40))
    box(893, 113, 15, 1, (52, 34, 40))
    lights.append((900, 102, 58, FIRE, 1.2))
    for x in (340, 820):
        tile(x, 152, (144, 55, 48, 38))


def light_up():
    """Darkens everything for night, then adds back every light."""
    small = 2
    across, down = np.meshgrid(np.arange(0, WIDTH, small) - MARGIN, np.arange(0, HEIGHT, small) - MARGIN)
    level = np.ones(across.shape + (3,)) * NIGHT
    for x in lamps:
        depth = down - 45
        edge = 7 + np.maximum(depth, 0) * 0.5
        cone = np.clip((edge + 10 - np.abs(across - x)) / 22, 0, 1) * np.clip(depth / 6, 0, 1)
        cone *= 1 - 0.7 * np.clip((depth - 96) / 34, 0, 1)
        level += (cone * cone * (3 - 2 * cone))[..., None] * np.array([0.62, 0.5, 0.2])
    for x, y, radius, colour, strength in lights:
        far = np.sqrt((across - x) ** 2 + ((down - y) * 1.1) ** 2) / radius
        level += (np.clip(1 - far, 0, 1) ** 1.6 * strength)[..., None] * np.array(colour)
    level = np.asarray(Image.fromarray(np.clip(level * 110, 0, 255).astype("uint8")).resize((WIDTH, HEIGHT), Image.BILINEAR)) / 110.0
    art = np.asarray(street).astype(float)
    art[..., :3] = np.clip(art[..., :3] * np.minimum(level, 1.45), 0, 255)
    lit = Image.fromarray(art.astype("uint8"), "RGBA")
    lit.alpha_composite(glow)
    halo = np.asarray(glow.filter(ImageFilter.GaussianBlur(4))).astype(float)
    final = np.asarray(lit).astype(float)
    final[..., :3] = np.clip(final[..., :3] + halo[..., :3] * (halo[..., 3:] / 255) * 0.35, 0, 255)
    return Image.fromarray(final.astype("uint8"), "RGBA")


def main():
    OUT.mkdir(exist_ok=True)
    far_city().convert("RGB").save(OUT / "skyline.png")
    flames().save(OUT / "flames.png")
    firehouse(-16, 144)
    pizza(128, 96)
    alley(224, 40)
    hotel(264, 144)
    laundry(408, 96)
    pharmacy(504, 96)
    alley(600, 44)
    cinema(644, 144)
    bar(788, 96)
    alley(884, 48)
    market(932, 96)
    burning_flats(1028, 144)
    hospital(1172, 124)
    ground()
    props()
    light_up().save(OUT / "street.png")


if __name__ == "__main__":
    main()
