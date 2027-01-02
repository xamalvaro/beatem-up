#!/usr/bin/env python3
"""Draws the rival from joints: each pose says where his joints are, and each
look says how he is built and dressed. Writes assets/gym/rival.png.
Needs Pillow and numpy.
"""
from pathlib import Path

import numpy as np
from PIL import Image

CELL, MIDDLE = 96, 42
INK = (12, 8, 18)
GREEN = (150, 255, 90)


def shade(colour, by):
    return tuple(max(0, min(255, int(c * by))) for c in colour)


def shifted(mask, by, axis):
    """One pixel over, without coming back in on the other side."""
    moved_over = np.roll(mask, by, axis)
    lost = [slice(None), slice(None)]
    lost[axis] = 0 if by > 0 else -1
    moved_over[tuple(lost)] = False
    return moved_over


class Canvas:
    """Parts are painted back to front, each with its own dark edge."""

    def __init__(self):
        self.rgb = np.zeros((CELL, CELL, 4), "uint8")
        ys, xs = np.mgrid[0:CELL, 0:CELL]
        self.x, self.y = xs - MIDDLE + 0.0, ys - (CELL - 2) + 0.0

    def paint(self, mask, colour, edge=True, light=True):
        if edge:
            wide = mask.copy()
            for axis, by in ((0, 1), (0, -1), (1, 1), (1, -1)):
                wide |= shifted(mask, by, axis)
            self.rgb[wide] = (*INK, 255)
        self.rgb[mask] = (*colour, 255)
        if light:  # lit from above left, dark below
            self.rgb[mask & ~shifted(mask, 1, 0)] = (*shade(colour, 1.28), 255)
            low = mask & (~shifted(mask, -1, 0) | ~shifted(mask, -1, 1))
            self.rgb[low] = (*shade(colour, 0.72), 255)

    def limb(self, a, b, r1, r2, colour, **how):
        (ax, ay), (bx, by) = a, b
        dx, dy = bx - ax, by - ay
        t = np.clip(((self.x - ax) * dx + (self.y - ay) * dy) / max(dx * dx + dy * dy, 0.01), 0, 1)
        self.paint(np.hypot(self.x - ax - t * dx, self.y - ay - t * dy) <= r1 + (r2 - r1) * t, colour, **how)

    def ball(self, at, rx, ry, colour, **how):
        self.paint(((self.x - at[0]) / rx) ** 2 + ((self.y - at[1]) / ry) ** 2 <= 1, colour, **how)

    def shape(self, points, colour, **how):
        inside = np.zeros((CELL, CELL), bool)
        for (ax, ay), (bx, by) in zip(points, points[1:] + points[:1]):
            crosses = (ay > self.y) != (by > self.y)
            with np.errstate(divide="ignore", invalid="ignore"):
                inside ^= crosses & (self.x < (bx - ax) * (self.y - ay) / (by - ay if by != ay else 1) + ax)
        self.paint(inside, colour, **how)

    def dots(self, points, colour):
        for x, y in points:
            row, column = int(round(y)) + CELL - 2, int(round(x)) + MIDDLE
            if 0 <= row < CELL and 0 <= column < CELL:
                self.rgb[row, column] = (*colour, 255)

    def line(self, points, colour):
        for (ax, ay), (bx, by) in zip(points, points[1:]):
            n = int(max(abs(bx - ax), abs(by - ay), 1))
            self.dots([(ax + (bx - ax) * i / n, ay + (by - ay) * i / n) for i in range(n + 1)], colour)


# Joints: hip, chest, head, then elbow and fist of the front (f) and back (b)
# arm, and knee and foot of both legs. Feet stand at y = 0, he faces right.
POSES = {
    "guard": dict(hip=(0, -22), chest=(2, -37), head=(7, -47), fe=(11, -31), ff=(17, -41), be=(-3, -29), bf=(9, -35), fk=(6, -12), ft=(8, -1), bk=(-5, -11), bt=(-10, -1)),
    "slip": dict(hip=(1, -20), chest=(-7, -33), head=(-9, -43), fe=(2, -28), ff=(7, -38), be=(-12, -25), bf=(-1, -31), fk=(9, -12), ft=(9, -1), bk=(-5, -11), bt=(-9, -1)),
    "cross": dict(hip=(3, -21), chest=(8, -35), head=(13, -44), fe=(8, -29), ff=(15, -36), be=(19, -36), bf=(32, -37), fk=(12, -12), ft=(13, -1), bk=(-6, -11), bt=(-14, -1)),
}


def champion(c, p):
    """Lean and tall, with his title belt, a mohawk and a torn robe."""
    skin, robe, gold, glove = (126, 158, 112), (122, 26, 44), (240, 190, 70), (206, 44, 48)
    hx, hy = p["hip"]
    cx, cy = p["chest"]
    c.shape([(cx - 6, cy - 4), (cx + 2, cy - 4), (hx - 4, hy + 4), (hx - 9, hy + 15), (hx - 12, hy + 9), (hx - 15, hy + 16), (hx - 18, hy + 7), (cx - 11, cy + 5)], robe)
    c.line([(cx - 9, cy + 4), (hx - 14, hy + 8)], gold)
    arm(c, p, "b", skin, glove, 2.6, 2.2, 4.4, 0.8)
    leg(c, p, "b", shade(skin, 0.8), (236, 232, 222), 3.2, 2.0, boot=(38, 36, 52))
    leg(c, p, "f", skin, (236, 232, 222), 3.4, 2.1, boot=(56, 52, 74))
    c.limb(p["hip"], p["chest"], 4.4, 6.0, skin)
    c.shape([(hx - 6, hy - 3), (hx + 6, hy - 3), (p["fk"][0] + 4, p["fk"][1] - 1), (hx, hy + 5), (p["bk"][0] - 4, p["bk"][1] - 1)], (34, 32, 46))
    c.line([(hx + 5, hy - 1), (p["fk"][0] + 3, p["fk"][1] - 2)], gold)
    c.shape([(hx - 6, hy - 5), (hx + 6, hy - 5), (hx + 6, hy - 1), (hx - 6, hy - 1)], gold)
    c.ball((hx + 2, hy - 3), 3.4, 3.4, (255, 224, 120))
    c.dots([(hx + 2, hy - 3), (hx + 3, hy - 3), (hx + 2, hy - 4)], (206, 44, 48))
    c.line([(cx, cy + 2), (cx + 4, cy + 3)], shade(skin, 0.6))
    c.line([(cx + 2, cy + 6), (cx + 1, cy + 9)], shade(skin, 0.6))
    veins(c, [(cx - 2, cy - 2), (cx, cy + 1), (cx - 2, cy + 4), (hx - 1, hy - 8)])
    head(c, p["head"], skin, 4.2, 5.0)
    x, y = p["head"]
    c.shape([(x - 5, y + 1), (x - 6, y - 5), (x - 3, y - 11), (x - 1, y - 7), (x + 1, y - 12), (x + 2, y - 8), (x + 5, y - 9), (x + 3, y - 4), (x - 1, y - 4)], (236, 196, 84))
    arm(c, p, "f", skin, glove, 3.0, 2.4, 4.8, 1.0)


def mutant(c, p):
    """One arm has grown huge and burst out of its glove."""
    skin, glove = (112, 146, 118), (66, 92, 190)
    hx, hy = p["hip"]
    cx, cy = p["chest"]
    leg(c, p, "b", (110, 26, 36), (110, 26, 36), 3.8, 2.8, boot=(44, 40, 56))
    leg(c, p, "f", (160, 36, 44), (160, 36, 44), 4.2, 3.0, boot=(64, 58, 78))
    # The grown arm, behind him, with bone at the knuckles.
    ex, ey = p["be"]
    fx, fy = p["bf"]
    big = (146, 116, 128)
    c.limb((cx - 4, cy - 1), (ex - 2, ey), 5.4, 5.6, big)
    c.limb((ex - 2, ey), (fx, fy + 1), 5.6, 6.6, big)
    c.ball((fx + 1, fy), 7.4, 7.0, shade(big, 1.08))
    far = max(np.hypot(fx - ex, fy - ey), 1)
    along = ((fx - ex) / far, (fy - ey) / far)
    for i in (-4, 0, 4):  # the knuckles point the way the fist goes
        c.ball((fx + along[0] * 7 - along[1] * i, fy + along[1] * 7 + along[0] * i), 1.6, 1.5, (238, 230, 206), light=False)
    veins(c, [(cx - 5, cy), (ex - 3, ey - 2), (ex, ey + 1), (fx - 4, fy - 1), (fx, fy + 3)])
    c.shape([(ex - 8, ey - 2), (ex - 4, ey - 6), (ex - 2, ey - 1), (ex - 5, ey + 3)], glove)
    c.limb(p["hip"], (cx, cy + 1), 5.4, 8.4, skin)
    c.ball((cx - 4, cy - 5), 5.4, 4.0, big)
    for i in range(3):
        c.line([(cx + 1, cy + 3 + i * 3), (cx + 6 - i, cy + 2 + i * 3)], (226, 216, 190))
    c.shape([(hx - 7, hy - 3), (hx + 7, hy - 3), (hx + 8, hy + 6), (hx + 2, hy + 3), (hx - 1, hy + 7), (hx - 7, hy + 4)], (186, 42, 50))
    c.line([(hx - 6, hy - 2), (hx + 6, hy - 2)], (232, 200, 110))
    x, y = p["head"][0], p["head"][1] + 3
    head(c, (x, y), skin, 4.4, 4.6)
    c.shape([(x - 5, y), (x - 5, y - 5), (x, y - 7), (x + 4, y - 5), (x + 1, y - 3), (x - 2, y - 2)], (214, 168, 70))
    c.line([(x + 1, y + 3), (x + 5, y + 3)], (238, 230, 206))
    arm(c, p, "f", skin, glove, 3.4, 2.8, 5.0, 1.0)


def phantom(c, p):
    """A hooded robe, chains around his fists, and only his eyes to see."""
    skin, robe, trim = (120, 138, 128), (40, 46, 92), (214, 218, 236)
    hx, hy = p["hip"]
    cx, cy = p["chest"]
    leg(c, p, "b", (28, 28, 46), (28, 28, 46), 2.8, 2.0, boot=(168, 40, 50))
    leg(c, p, "f", (38, 38, 60), (38, 38, 60), 3.0, 2.1, boot=(206, 52, 60))
    arm(c, p, "b", shade(robe, 0.75), (150, 34, 44), 3.4, 3.0, 4.6, 1.0)
    chain(c, p["be"], p["bf"])
    c.shape([(cx - 7, cy - 3), (cx + 6, cy - 3), (hx + 6, hy), (hx + 9, hy + 11), (hx + 5, hy + 8), (hx + 3, hy + 13), (hx, hy + 7), (hx - 4, hy + 16), (hx - 7, hy + 10), (hx - 12, hy + 15), (hx - 12, hy + 4), (hx - 7, hy - 4)], robe)
    c.line([(cx + 3, cy - 2), (hx + 2, hy), (hx + 4, hy + 8)], trim)
    c.line([(hx - 6, hy - 4), (hx + 5, hy - 4)], trim)
    c.line([(hx - 6, hy - 3), (hx + 5, hy - 3)], trim)
    c.line([(hx + 4, hy - 2), (hx + 7, hy + 4)], trim)
    x, y = p["head"]
    c.shape([(x - 7, y + 7), (x - 7, y - 3), (x - 4, y - 8), (x + 1, y - 9), (x + 6, y - 5), (x + 6, y + 1), (x + 4, y + 7)], robe)
    c.ball((x + 3, y), 3.2, 4.4, (10, 10, 20), light=False)
    c.dots([(x + 3, y - 1), (x + 4, y - 1), (x + 6, y - 1)], GREEN)
    c.line([(x + 1, y - 8), (x + 6, y - 5)], trim)
    arm(c, p, "f", robe, (206, 52, 60), 3.6, 3.2, 5.0, 1.0)
    chain(c, p["fe"], p["ff"])


def arm(c, p, side, skin, glove, upper, fore, fist, light):
    sx, sy = p["chest"]
    shoulder = (sx + (2 if side == "f" else -3), sy - 1)
    elbow, hand = p[side + "e"], p[side + "f"]
    c.limb(shoulder, elbow, upper + 0.4, upper, shade(skin, light))
    c.limb(elbow, hand, upper, fore, shade(skin, light))
    c.ball(hand, fist, fist * 0.94, shade(glove, light))
    c.dots([(hand[0] - 1, hand[1] - 2), (hand[0], hand[1] - 2)], shade(glove, 1.7))


def leg(c, p, side, thigh, shin, upper, lower, boot):
    hx, hy = p["hip"]
    knee, foot = p[side + "k"], p[side + "t"]
    c.limb((hx + (2 if side == "f" else -2), hy), knee, upper + 0.6, upper, thigh)
    c.limb(knee, (foot[0], foot[1] - 2), upper - 0.4, lower, shin)
    c.limb((foot[0], foot[1] - 5), (foot[0], foot[1] - 1), 2.2, 2.2, boot)
    c.limb((foot[0], foot[1]), (foot[0] + 3, foot[1]), 1.6, 1.3, boot)


def head(c, at, skin, rx, ry):
    x, y = at
    c.limb((x - 2, y + 6), (x - 1, y + 3), 2.0, 2.0, shade(skin, 0.8))
    c.ball((x, y), rx, ry, skin)
    c.dots([(x + 2, y - 1), (x + 3, y - 1)], GREEN)
    c.line([(x + 1, y + 2), (x + 3, y + 2)], shade(skin, 0.5))


def veins(c, points):
    c.line(points, GREEN)


def chain(c, elbow, hand):
    for i in range(4):
        t = 0.35 + i * 0.2
        x, y = elbow[0] + (hand[0] - elbow[0]) * t, elbow[1] + (hand[1] - elbow[1]) * t
        c.dots([(x, y - 3), (x - 1, y), (x, y + 2)], (222, 226, 240))
        c.dots([(x + 1, y - 2), (x, y + 1)], (120, 126, 156))


LOOKS = {"champion": champion, "mutant": mutant, "phantom": phantom}


def moved(pose, lean=0, drop=0, **joints):
    """The same pose with the upper body tilted or lowered, and some joints placed anew."""
    new = {}
    for name, (x, y) in pose.items():
        if name not in ("ft", "bt"):
            share = min(1.0, max(0.0, (-y - 10) / 36))
            x, y = x + lean * share, y + drop * (0.5 if name in ("fk", "bk") else 1)
        new[name] = (x, y)
    return new | joints


# His huge fist hangs low behind him until he swings it.
G = POSES["guard"] | dict(be=(-12, -31), bf=(-15, -17))
WIDE = dict(fk=(12, -12), ft=(13, -1), bk=(-6, -11), bt=(-14, -1))
LOW = moved(G, 2, 9, hip=(-1, -15), fk=(10, -11), bk=(-8, -8), bt=(-11, -1))
REELS = moved(G, -8, 0, fe=(6, -27), ff=(12, -22), be=(-15, -30), bf=(-17, -21))
DAZED = moved(G, 0, 3, head=(5, -42), fe=(8, -25), ff=(10, -15), be=(-6, -25), bf=(-5, -15))
# Limp, for lying down: drawn upright, then turned over.
LIMP = moved(G, -3, 0, fe=(6, -28), ff=(8, -19), be=(-9, -28), bf=(-10, -19), fk=(2, -11), ft=(3, -1), bk=(-3, -11), bt=(-4, -1))
ROWS = [
    # 0 bouncing on his toes
    [G, moved(G, 0, 1), moved(G, 1, 0), moved(G, 1, 2)],
    # 1 shuffling
    [moved(G, 2, 1, **WIDE), moved(G, 1, 0), moved(G, 2, 1, fk=(10, -13), ft=(13, -3), bk=(-5, -11), bt=(-9, -1)), moved(G, 1, 0, fk=(4, -11), ft=(5, -1), bk=(-3, -11), bt=(-6, -3))],
    # 2 slipping: back out of reach, then under and in
    [moved(G, -7, 1), POSES["slip"] | dict(be=(-20, -27), bf=(-22, -14), head=(-13, -42), chest=(-9, -33)), moved(LOW, -4, 1), moved(LOW, 5, 3)],
    # 3 jab
    [moved(G, -2, 1, fe=(6, -28), ff=(11, -36)), moved(G, -4, 1, fe=(2, -28), ff=(8, -35)),
     moved(G, 4, 0, fe=(18, -36), ff=(32, -38), fk=(9, -12), ft=(12, -1)), moved(G, 2, 0, fe=(14, -32), ff=(24, -38))],
    # 4 cross
    [moved(G, -2, 1, be=(-11, -31), bf=(-5, -33)), moved(G, -5, 2, be=(-17, -32), bf=(-14, -37)),
     POSES["cross"] | dict(be=(17, -35), bf=(28, -36)), POSES["cross"], moved(G, 4, 0, be=(9, -31), bf=(19, -34), **WIDE)],
    # 5 body blow, from a crouch
    [moved(LOW, 0, 0, be=(-12, -19), bf=(-8, -14)), moved(LOW, -3, 3, be=(-16, -19), bf=(-16, -12)),
     moved(LOW, 6, 3, be=(17, -20), bf=(32, -17), **WIDE), moved(LOW, 4, 1, be=(12, -20), bf=(23, -19), **WIDE)],
    # 6 uppercut
    [moved(LOW, 0, 1, be=(-9, -17), bf=(-3, -12)), moved(LOW, -1, 5, be=(-13, -14), bf=(-9, -6)),
     moved(G, 3, 0, be=(12, -32), bf=(20, -43), fe=(8, -28), ff=(13, -33)),
     moved(G, 1, -4, be=(11, -44), bf=(14, -60), fe=(7, -30), ff=(10, -36), fk=(9, -17), ft=(8, -5), bk=(-3, -13), bt=(-7, -1)),
     moved(G, 1, 0, be=(8, -34), bf=(14, -48), fe=(8, -29), ff=(12, -36))],
    # 7 hit, and dizzy
    [moved(REELS, 2, 0), moved(REELS, -4, 2), moved(DAZED, -3), DAZED, moved(DAZED, 5, 1), moved(DAZED, 2)],
    # 8 going down
    [moved(REELS, -5, 2), (moved(LIMP, fe=(9, -34), ff=(17, -40), fk=(6, -13), ft=(4, -3)), 55, 7), (moved(LIMP, fk=(7, -13), ft=(3, -4)), 90, 0), (LIMP, 90, 0)],
    # 9 banging his gloves together: he knows that move now
    [moved(G, 0, 0, fe=(13, -30), ff=(14, -36), be=(-1, -29), bf=(5, -36)), moved(G, 1, 1, fe=(15, -28), ff=(20, -35), be=(-5, -28), bf=(0, -34))],
]


def drawing(look, pose):
    """A pose, or a pose with the angle to turn it over by and how high it floats."""
    if isinstance(pose, tuple):
        pose, angle, lift = pose
        turned = drawing(look, pose).rotate(angle, Image.NEAREST, expand=True)
        turned = turned.crop(turned.getbbox())
        fallen = Image.new("RGBA", (CELL, CELL))
        fallen.paste(turned, (MIDDLE - turned.width * 6 // 10, CELL - turned.height - lift))
        return fallen
    canvas = Canvas()
    LOOKS[look](canvas, POSES[pose] if isinstance(pose, str) else pose)
    return Image.fromarray(canvas.rgb)


def sheet(look):
    picture = Image.new("RGBA", (CELL * 6, CELL * len(ROWS)))
    for y, row in enumerate(ROWS):
        for x, pose in enumerate(row):
            picture.paste(drawing(look, pose), (x * CELL, y * CELL))
    return picture


LOOK = "mutant"

if __name__ == "__main__":
    sheet(LOOK).save(Path(__file__).resolve().parent.parent / "assets/gym/rival.png")
