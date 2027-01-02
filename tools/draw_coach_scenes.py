#!/usr/bin/env python3
"""Draws the two scenes with the old coach: him on his feet and on his bicycle,
the hero on his morning run, and the waterfront at sunrise. Needs Pillow.
"""
import math
import random

from PIL import Image, ImageDraw

import draw_boxing as boxing
import draw_coach as boxer
from draw_boxing import CELL, Canvas, MIDDLE, pose
from draw_coach import COACH_COLOURS, OUT, STANCE, box, limb, upper

HOOD, HOOD_SHADE, SWEATS = (150, 156, 168), (104, 110, 126), (112, 118, 134)
TYRE, FRAME, SPOKE, CHROME = (34, 34, 42), (214, 74, 58), (150, 150, 164), (206, 210, 222)
BIKE_COLOURS = COACH_COLOURS | {"tyre": TYRE, "frame": FRAME, "spoke": SPOKE, "chrome": CHROME}
STRIDE = 8


def standing(near, far, mouth=0, lean=0.0, finger=None, top=-26.0):
    """On his feet, facing left. `lean` moves his shoulders over his toes."""
    c = Canvas()
    for hip, foot in ((4, 5), (1, -3)):
        knee = boxing.bend((hip, -13), (foot, -3), (5.8, 5.6), 1)
        c.limb((hip, -13), knee, 2.8, 2.4, "track")
        c.limb(knee, (foot, -3), 2.4, 1.8, "track")
        c.limb((foot - 2.5, -1), (foot + 1, -1), 1.1, 1.3, "shoe")
    upper(c, -lean, top, near, far, mouth)
    if finger:
        c.dots([(near[0] + finger[0] * i, near[1] + finger[1] * i) for i in (2, 3)], "face")
    return c


STANDING = [
    standing((-9, -17), (-3, -16), 0, 3, (-1, 1), -24.5), standing((-9, -37), (-3, -16), 1, 2, (0, -1), -25), standing((-9, -15), (-3, -16), 1, 3, (-1, 1), -24),
    standing((-8, -38), (-11, -35), 1, 0), standing((3, -16), (-2, -16), 0), standing((-8, -27), (-3, -17), 1)]


def wheel(c, x, turn):
    middle = (x, -6.5)
    for i in range(80):
        angle = i * math.tau / 80
        for radius, kind in ((6.4, "ink"), (5.5, "tyre")):
            c.dots([(middle[0] + math.cos(angle) * radius, middle[1] + math.sin(angle) * radius)], kind)
    for i in range(4):
        angle = turn + i * math.pi / 2
        c.dots([(middle[0] + math.cos(angle) * r, middle[1] + math.sin(angle) * r) for r in (1, 2, 3, 4)], "spoke")
    c.dots([middle], "chrome")


def cycling(turn, mouth, looks_back=False):
    """He rides to the left. `turn` is where the pedals are."""
    c = Canvas()
    crank = (1, -7)
    pedals = [(crank[0] + math.cos(turn + half) * 3.0, crank[1] + math.sin(turn + half) * 3.0) for half in (math.pi, 0)]
    hip = (5, -18)
    ride_leg(c, hip, pedals[0])
    for x in (-11, 11):
        wheel(c, x, -turn)
    for a, b in (((-11, -6.5), (-8, -18)), ((-8, -16), crank), ((-8, -16), (5, -16)), (crank, (5, -16)), (crank, (11, -6.5)), ((5, -16), (11, -6.5))):
        c.limb(a, b, 0.5, 0.5, "frame")
    c.limb((-9.5, -20), (-7, -20), 0.6, 0.6, "chrome")
    c.limb((3, -18), (8, -18), 0.8, 1.0, "tyre")
    ride_leg(c, hip, pedals[1])
    near = (-2, -37) if looks_back else (-7, -21)
    upper(c, 2, -28.5, near, (-7.5, -21), mouth)
    return c


def ride_leg(c, hip, pedal):
    knee = boxing.bend(hip, (pedal[0], pedal[1] - 2), (6.4, 6.4), 1)
    c.limb(hip, knee, 2.5, 2.2, "track")
    c.limb(knee, (pedal[0], pedal[1] - 2), 2.1, 1.6, "track")
    c.limb((pedal[0] - 2.5, pedal[1] - 0.6), (pedal[0] + 0.8, pedal[1] - 0.6), 0.9, 1.1, "shoe")


CYCLING = [cycling(-i * math.pi / 2, 0) for i in range(4)] + [cycling(-i * math.pi / 2, 1, True) for i in range(4)]


def jogging(i, hood):
    """One of eight steps. Feet go round, and the fists swing against them."""
    at = i * math.tau / STRIDE
    feet = [(1 + math.cos(at + half) * 8.5, min(math.sin(at + half) * 5.5 - 1.5, 0)) for half in (0, math.pi)]
    hop = -abs(math.sin(at)) * 1.4
    swing = math.cos(at) * 4.5
    step = pose(STANCE, hip=(0, -13 + hop), chest=(2.5, -19.5 + hop), head=(4, -26 + hop), ft=feet[0], bt=feet[1],
                ff=(7 - swing, -19 + hop), bf=(6 + swing, -19 + hop))
    return pose(step, over=[hooded(step["head"])]) if hood else step


def hooded(head):
    def paint(c):
        x, y = head
        for dx, dy in [(i, j) for i in range(-4, 2) for j in (-4, -3)] + [(i, j) for i in (-4, -3, -2) for j in range(-2, 4)] + [(-1, -2), (0, -2), (-1, 3)]:
            c.dots([(x + dx, y + dy)], "hood_shade" if dx == -4 or dy == 3 else "hood")
        c.dots([(x + i, y - 5) for i in range(-3, 1)] + [(x - 5, y + j) for j in range(-3, 4)] + [(x + 2, y - 4), (x + 2, y - 3), (x - 4, y - 4)], "ink")
    return paint


OFF = [
    pose(STANCE, hip=(0, -13), chest=(0, -19.5), head=(1.5, -26), ff=(5, -15), fs=-1, bf=(1, -14), ft=(6, 0), bt=(-6, 0)),
    pose(STANCE, hip=(0, -13.5), chest=(0, -21), head=(1, -27.5), ff=(6, -35), bf=(-4, -36), bs=-1, ft=(6, 0), bt=(-6, 0))]
RUNNER = [[jogging(i, True) for i in range(STRIDE)], [jogging(i, False) for i in range(STRIDE)], [pose(OFF[0], over=[hooded(OFF[0]["head"])]), pose(OFF[1], over=[hooded(OFF[1]["head"])]), OFF[1]]]


def sweats(kind, x, y, p):
    if kind == "shirt" or kind == "sleeve" or kind == "hood":
        return HOOD
    if kind == "hood_shade":
        return HOOD_SHADE
    if kind[1:] in ("thigh", "shin"):
        return SWEATS
    return boxer.boxer(kind, x, y, p)


def draw_runner():
    sheet = Image.new("RGBA", (STRIDE * CELL, len(RUNNER) * CELL))
    for row, poses in enumerate(RUNNER):
        for column, p in enumerate(poses):
            in_sweats = row == 0 or row == 2 and column < 2
            canvas = boxing.draw(p)
            for (x, y), kind in canvas.kind.items():
                if not (0 <= x < CELL and 0 <= y < CELL):
                    continue
                at = (x - MIDDLE, y - CELL)
                colour = (sweats if in_sweats else boxer.boxer)(kind, *at, p)
                if colour:
                    sheet.putpixel((column * CELL + x, row * CELL + y), (*colour, 255))
    sheet.save(OUT / "runner.png")
    hoodie = Canvas()
    hoodie.limb((0, -12), (0, -6), 4.2, 4.6, "shirt")
    hoodie.limb((-3, -12), (-9, -7), 2.0, 1.6, "shirt")
    hoodie.limb((3, -12), (9, -15), 2.0, 1.6, "shirt")
    hoodie.limb((0, -15), (1, -15), 2.4, 2.4, "shade")
    image = Image.new("RGBA", (24, 20))
    for (x, y), kind in hoodie.kind.items():
        image.putpixel((x - MIDDLE + 12, y - CELL + 20), (*{"shirt": HOOD, "shade": HOOD_SHADE, "ink": boxing.INK}[kind], 255))
    image.save(OUT / "hoodie.png")


def draw_row(canvases, name):
    sheet = Image.new("RGBA", (len(canvases) * CELL, CELL))
    for column, canvas in enumerate(canvases):
        for (x, y), kind in canvas.kind.items():
            if 0 <= x < CELL and 0 <= y < CELL:
                sheet.putpixel((column * CELL + x, y), (*BIKE_COLOURS[kind], 255))
    sheet.save(OUT / name)


# The waterfront. The ground is on row 158, as in the street.
WIDE, TALL, GROUND = 352, 212, 158
SKY = [(58, 46, 110), (92, 58, 130), (146, 74, 140), (206, 96, 128), (240, 132, 104), (252, 172, 96), (255, 210, 122)]
SUN, SUN_EDGE = (255, 244, 196), (255, 226, 140)
HORIZON = 112


def draw_sky():
    image = Image.new("RGB", (WIDE, TALL))
    draw = ImageDraw.Draw(image)
    for y in range(HORIZON):
        # Flat bands with a dithered row between them.
        share = y / HORIZON * (len(SKY) - 0.01)
        band = int(share)
        for x in range(WIDE):
            soft = share - band > 0.75 and (x + y) % 2 == 0 and band + 1 < len(SKY)
            image.putpixel((x, y), SKY[band + soft])
    draw.ellipse((206, 54, 270, 118), fill=SUN_EDGE)
    draw.ellipse((210, 58, 266, 114), fill=SUN)
    for x, y, long in ((30, 30, 60), (52, 34, 44), (130, 48, 70), (152, 52, 40), (270, 26, 54), (290, 30, 40), (60, 72, 50), (292, 70, 60)):
        draw.rectangle((x, y, x + long, y + 2), fill=(250, 158, 132) if y > 40 else (168, 92, 150))
    for y in range(HORIZON, TALL):
        share = (y - HORIZON) / 40
        draw.line((0, y, WIDE, y), fill=tuple(round(a + (b - a) * min(share, 1)) for a, b in zip((232, 132, 116), (86, 66, 132))))
    luck = random.Random(4)
    for y in range(HORIZON + 1, GROUND - 10, 2):
        near_sun = 32 - (y - HORIZON) * 0.3
        for _ in range(9):
            x = 238 + luck.gauss(0, near_sun)
            draw.line((x - luck.randint(2, 8), y, x + luck.randint(2, 8), y), fill=SUN_EDGE)
        for _ in range(5):
            x = luck.randint(0, WIDE)
            draw.line((x, y, x + luck.randint(4, 14), y), fill=(246, 168, 136))
    image.save(OUT / "dawn_sky.png")


def draw_city():
    """Across the water, with a bridge. It repeats every 640 pixels."""
    image = Image.new("RGBA", (640, TALL))
    draw = ImageDraw.Draw(image)
    luck = random.Random(12)
    for colour, low, high, lit in (((150, 78, 128), 26, 56, None), ((98, 54, 112), 12, 36, (255, 206, 120))):
        x = 0
        while x < 430:
            wide = luck.randint(14, 34)
            tall = luck.randint(low, high)
            top = HORIZON - tall
            draw.rectangle((x, top, min(x + wide, 430), HORIZON), fill=colour)
            if luck.random() < 0.3:
                draw.line((x + wide // 2, top - 8, x + wide // 2, top), fill=colour)
            if lit:
                for wx in range(x + 3, min(x + wide - 2, 428), 4):
                    for wy in range(top + 4, HORIZON - 3, 5):
                        if luck.random() < 0.2:
                            draw.rectangle((wx, wy, wx + 1, wy + 1), fill=lit)
            x += wide + luck.choice((0, 0, 3))
    dark = (98, 54, 112)
    draw.rectangle((424, 98, 640, 101), fill=dark)
    for tower in (478, 586):
        draw.rectangle((tower, 62, tower + 5, HORIZON + 2), fill=dark)
    for x in range(424, 640):
        nearest = min(abs(x - 480), abs(x - 588))
        y = 64 + min(nearest / 54, 1) ** 0.6 * 30 if 480 <= x <= 588 else 64 + min(nearest / 56, 1) * 33
        draw.rectangle((x, y, x, y + 1), fill=dark)
        if x % 6 == 0:
            draw.line((x, y, x, 98), fill=dark)
    image.save(OUT / "dawn_city.png")


def draw_path():
    """The path by the water: a railing, lamps, and planks. Repeats every 160."""
    image = Image.new("RGBA", (160, TALL))
    draw = ImageDraw.Draw(image)
    rail, shine = (58, 38, 84), (244, 150, 116)
    draw.rectangle((0, GROUND - 8, 160, TALL), fill=(120, 82, 110))
    draw.rectangle((0, GROUND - 8, 160, GROUND - 7), fill=shine)
    for i, y in enumerate(range(GROUND - 1, TALL, 9)):
        draw.line((0, y, 160, y), fill=(92, 62, 98))
        for x in range(i * 37 % 53, 160, 53):
            draw.line((x, y, x, y + 8), fill=(92, 62, 98))
    for x in range(0, 160, 20):
        draw.rectangle((x, GROUND - 26, x + 1, GROUND - 8), fill=rail)
    for y in (GROUND - 27, GROUND - 18):
        draw.rectangle((0, y, 160, y + 1), fill=rail)
    draw.line((0, GROUND - 28, 160, GROUND - 28), fill=shine)
    draw.rectangle((90, 70, 92, GROUND - 8), fill=rail)
    draw.rectangle((86, 66, 96, 70), fill=rail)
    draw.rectangle((88, 71, 94, 73), fill=(255, 236, 170))
    draw.rectangle((88, GROUND - 11, 94, GROUND - 8), fill=rail)
    image.save(OUT / "dawn_path.png")


if __name__ == "__main__":
    draw_row(STANDING, "coach_standing.png")
    draw_row(CYCLING, "coach_cycling.png")
    draw_runner()
    draw_sky()
    draw_city()
    draw_path()
