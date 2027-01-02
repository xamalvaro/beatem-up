#!/usr/bin/env python3
"""Draws Daniel, the rival, from joints. A move is a few key poses, and the
drawings between them are worked out, so his weight shifts as a boxer's does.
Writes assets/gym/rival.png. Needs Pillow and numpy.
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


# How long his bones are: upper arm, forearm, thigh, shin.
ARM = (10.5, 11.5)
LEG = (10.5, 9.6)
JOINTS = ("hip", "chest", "head", "fe", "ff", "be", "bf", "fk", "ft", "bk", "bt")


def bend(start, end, lengths, side):
    """Where the elbow or knee goes. `side` 1 bends it down and back, -1 forward."""
    (ax, ay), (bx, by) = start, end
    dx, dy = bx - ax, by - ay
    far = max(np.hypot(dx, dy), 0.01)
    upper, lower = lengths
    along = np.clip((far * far + upper * upper - lower * lower) / (2 * far), -upper, upper)
    out = np.sqrt(max(upper * upper - along * along, 0.0)) * side
    return ax + (dx * along - dy * out) / far, ay + (dy * along + dx * out) / far


def pose(base=None, **joints):
    """A key pose. Joints not given come from `base`. Feet stand at y = -1, he faces right.
    fh and bh are how high the heels are. The elbow of his huge arm is placed by hand."""
    new = dict(base or {}) | joints
    cx, cy = new["chest"]
    hx, hy = new["hip"]
    if "fe" not in joints:
        new["fe"] = bend((cx + 2, cy - 1), new["ff"], ARM, 1)
    for side, at in (("f", hx + 2), ("b", hx - 2)):
        foot = new[side + "t"]
        new[side + "k"] = bend((at, hy), (foot[0], foot[1] - 2 - new[side + "h"]), LEG, -1)
    return new


def between(a, b, share):
    mixed = {name: tuple(p + (q - p) * share for p, q in zip(a[name], b[name])) for name in JOINTS}
    for heel in ("fh", "bh"):
        mixed[heel] = a[heel] + (b[heel] - a[heel]) * share
    return mixed


SMOOTH = lambda t: t * t * (3 - 2 * t)
SNAP = lambda t: 1 - (1 - t) ** 2.5
GATHER = lambda t: t ** 2


def play(start, *steps):
    """Drawings from pose to pose. Each step is a pose, how many drawings it takes, and how it speeds up."""
    drawings = []
    for target, count, ease in steps:
        drawings += [between(start, target, ease((i + 1) / count)) for i in range(count)]
        start = target
    return drawings


def paint_daniel(c, p):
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
    knee, (fx, fy), heel = p[side + "k"], p[side + "t"], p[side + "h"]
    ankle = (fx, fy - 2 - heel)
    c.limb((hx + (2 if side == "f" else -2), hy), knee, upper + 0.6, upper, thigh)
    c.limb(knee, ankle, upper - 0.4, lower, shin)
    c.limb((ankle[0] + (knee[0] - ankle[0]) * 0.3, ankle[1] - 3), ankle, 2.2, 2.2, boot)
    c.limb((ankle[0], ankle[1] + 2), (fx + 3.5, fy), 1.7, 1.4, boot)


def head(c, at, skin, rx, ry):
    x, y = at
    c.limb((x - 2, y + 6), (x - 1, y + 3), 2.0, 2.0, shade(skin, 0.8))
    c.ball((x, y), rx, ry, skin)
    c.dots([(x + 2, y - 1), (x + 3, y - 1)], GREEN)
    c.line([(x + 1, y + 2), (x + 3, y + 2)], shade(skin, 0.5))


def veins(c, points):
    c.line(points, GREEN)


# His stance: side on, chin down, lead glove out, the huge fist cocked by his shoulder.
G = pose(hip=(-1, -21.5), chest=(1, -36.5), head=(7, -46.5), ff=(16, -40), be=(-15, -29), bf=(-10, -41), ft=(7, -1), bt=(-9, -1), fh=0, bh=2)
FRONT = pose(G, hip=(1, -20.5), chest=(4, -35), head=(10, -44.5), ff=(19, -39), be=(-12, -26), bf=(-8, -38), fh=0, bh=4)
BACK = pose(G, hip=(-3, -21), chest=(-2, -36), head=(3, -46), ff=(13, -39), be=(-18, -28), bf=(-13, -39), fh=2, bh=0)
UP = pose(G, hip=(-1, -22.5), chest=(1, -37.5), head=(7, -47.5), ff=(16, -41), be=(-15, -30), bf=(-11, -42), fh=2, bh=3)
BOUNCE = play(G, (FRONT, 3, SMOOTH), (UP, 2, SMOOTH), (BACK, 3, SMOOTH), (UP, 2, SMOOTH))
# The lead foot reaches out, then the back foot catches up. His feet never cross.
REACH = pose(G, hip=(1, -20.5), chest=(4, -35.5), head=(10, -45), ff=(19, -38), ft=(14, -3), bt=(-10, -1), bh=3)
PLANT = pose(REACH, hip=(2, -20), ft=(14, -1), bt=(-9, -1), bh=3)
DRAG = pose(G, hip=(1, -21.5), chest=(3, -36.5), ft=(11, -1), bt=(-5, -3), bh=3)
STEP = play(G, (REACH, 2, SMOOTH), (PLANT, 2, SMOOTH), (DRAG, 2, SMOOTH), (G, 2, SMOOTH))

# Jab: a small load, then the shoulder goes with it and the front foot steps.
JAB_LOAD = pose(G, hip=(-3, -20), chest=(-2, -35), head=(4, -44), ff=(11, -38), be=(-16, -27), bf=(-10, -39), fh=1, bh=0)
JAB_OUT = pose(G, hip=(4, -19.5), chest=(9, -35), head=(11, -43), ff=(34, -38), be=(-7, -28), bf=(-5, -40), ft=(14, -1), bt=(-11, -1), bh=3)
# Cross: hips and shoulders turn, the back heel comes up, the lead glove guards his chin.
CROSS_LOAD = pose(G, hip=(-4, -19), chest=(-4, -34), head=(2, -43), ff=(13, -39), be=(-21, -33), bf=(-17, -42), fh=1, bh=0)
CROSS_TURN = pose(G, hip=(3, -19), chest=(6, -33), head=(11, -41), ff=(17, -41), be=(5, -33), bf=(15, -38), ft=(12, -1), bh=3, bt=(-11, -1))
CROSS_OUT = pose(G, hip=(5, -18), chest=(11, -33), head=(14, -40), ff=(16, -41), be=(22, -35), bf=(34, -36), ft=(15, -1), bt=(-13, -1), bh=3)
# Body blow: knees first, head off to the side, then up through the ribs.
BODY_LOAD = pose(G, hip=(-3, -15), chest=(2, -27), head=(9, -35), ff=(17, -34), be=(-16, -21), bf=(-15, -13), ft=(11, -1), bt=(-12, -1), bh=2)
BODY_OUT = pose(G, hip=(4, -14), chest=(11, -26), head=(13, -34), ff=(17, -36), be=(20, -20), bf=(34, -17), ft=(15, -1), bt=(-15, -1), bh=3)
# Uppercut: he drops, then his legs drive the fist straight up.
UPPER_LOAD = pose(G, hip=(-2, -14), chest=(3, -25), head=(11, -32), ff=(18, -33), be=(-12, -14), bf=(-5, -8), ft=(10, -1), bt=(-12, -1), bh=3)
UPPER_DRIVE = pose(G, hip=(3, -19.5), chest=(6, -33), head=(8, -43), ff=(14, -37), be=(14, -27), bf=(21, -37), ft=(11, -1), bh=4)
UPPER_OUT = pose(G, hip=(4, -23), chest=(5, -39), head=(4, -49), ff=(11, -35), be=(14, -46), bf=(16, -61), ft=(10, -2), bt=(-6, -1), fh=3, bh=7)
# Slip: his head draws a U, back and under the punch, and comes up loaded.
SLIP_BACK = pose(G, hip=(-4, -18), chest=(-9, -31), head=(-9, -41), ff=(5, -38), be=(-22, -24), bf=(-19, -36), fh=2, bh=0)
SLIP_UNDER = pose(G, hip=(-2, -14), chest=(3, -24), head=(8, -31), ff=(17, -32), be=(-14, -19), bf=(-15, -30), ft=(11, -1), bt=(-12, -1), bh=2)
SLIP_UP = pose(CROSS_LOAD, hip=(0, -16), chest=(3, -31), head=(10, -40), ff=(17, -39))
# Parry: the lead glove slaps the blow down and across while the huge fist loads.
SWAT_UP = pose(G, hip=(-2, -20.5), chest=(-1, -35.5), head=(4, -45.5), ff=(17, -47), be=(-19, -30), bf=(-15, -41))
SWAT_DOWN = pose(G, hip=(0, -20), chest=(2, -35), head=(5, -45), ff=(23, -27), be=(-20, -32), bf=(-17, -42), ft=(11, -1), bh=1)
# Hit, and thrown off balance.
REEL = pose(G, hip=(-5, -19), chest=(-10, -33), head=(-13, -43), ff=(9, -25), be=(-21, -27), bf=(-22, -15), ft=(8, -1), bt=(-14, -1), fh=3, bh=0)
REEL_LOW = pose(G, hip=(-4, -17), chest=(-3, -31), head=(3, -38), ff=(10, -23), be=(-16, -23), bf=(-17, -11), ft=(8, -1), bt=(-12, -1))
# Limp, for lying down: drawn upright, then turned over.
LIMP = pose(G, hip=(0, -22), chest=(-1, -37), head=(3, -47), fe=(6, -28), ff=(8, -19), be=(-11, -28), bf=(-11, -17), ft=(3, -1), bt=(-4, -1), bh=0)
THROWN = pose(LIMP, fe=(9, -34), ff=(17, -40), ft=(7, -4), bt=(-3, -1), fh=2)
# He knows that move now: gloves together, chin out.
BANG_OPEN = pose(G, ff=(21, -35), be=(-9, -26), bf=(-4, -34), head=(8, -46))
BANG = pose(G, hip=(0, -19), chest=(3, -35), ff=(13, -34), be=(-3, -25), bf=(7, -33), head=(9, -44))
# The earthquake: the fist goes up over his head, he rises on his toes, and it all comes down.
QUAKE_DIP = pose(G, hip=(-2, -14), chest=(-1, -28), head=(5, -37), ff=(15, -32), be=(-17, -22), bf=(-19, -12), bh=3)
QUAKE_UP = pose(G, hip=(-2, -23), chest=(-4, -38), head=(1, -48), ff=(14, -46), be=(-11, -51), bf=(-7, -65), ft=(8, -1), bt=(-9, -1), fh=3, bh=5)
QUAKE_TOP = pose(QUAKE_UP, hip=(-3, -22), chest=(-7, -37), head=(-2, -47), ff=(12, -48), be=(-17, -49), bf=(-18, -63))
QUAKE_ARC = pose(G, hip=(3, -19), chest=(8, -33), head=(13, -42), ff=(12, -32), be=(18, -43), bf=(28, -48), ft=(13, -1), bh=4, bt=(-11, -1))
QUAKE_DOWN = pose(G, hip=(1, -14), chest=(13, -21), head=(19, -28), ff=(6, -17), be=(22, -16), bf=(27, -4), ft=(13, -1), bt=(-16, -1), bh=3)
TUG = pose(QUAKE_DOWN, hip=(-1, -13), chest=(8, -23), head=(12, -32), ff=(10, -15), be=(20, -17), bf=(27, -5), bh=1, bt=(-14, -1))
# Feeling amazing: chest out, the huge arm flexed.
HUNCHED = pose(G, hip=(-1, -20.5), chest=(3, -33), head=(9, -39), ff=(9, -17), be=(-11, -24), bf=(-11, -11), ft=(5, -1), bt=(-7, -1), bh=0)
TWITCH = pose(HUNCHED, chest=(2, -33), head=(6, -41), ff=(10, -18))
FLEX = pose(G, hip=(0, -22), chest=(-3, -38), head=(0, -49), ff=(13, -51), be=(-19, -40), bf=(-14, -56), ft=(9, -1), bt=(-10, -1), bh=0)
FLEX_MORE = pose(FLEX, chest=(-4, -38), head=(-2, -49), ff=(12, -53), be=(-20, -42), bf=(-13, -58))


def punch(load, turn, out):
    """Six drawings of warning, two of the blow, and six back to his stance."""
    return play(G, (load, 5, SMOOTH), (between(load, turn, 0.35), 1, GATHER), (between(turn, out, 0.6), 1, SNAP), (out, 1, SNAP), (out, 1, SNAP), (G, 5, SMOOTH))


def tipping():
    """Each drawing of his fall, with its angle and how high he is off the ground."""
    poses = play(REEL, (THROWN, 4, SMOOTH), (LIMP, 4, SMOOTH))
    return list(zip(poses, (12, 30, 52, 74, 90, 90, 90, 90), (1, 4, 7, 6, 0, 2, 1, 0)))


# The rows that scripts/combat/rival.gd reads, in order.
ROWS = [
    BOUNCE,
    STEP,
    play(G, (SLIP_BACK, 3, SNAP), (SLIP_UNDER, 3, SMOOTH), (SLIP_UP, 3, SMOOTH)),
    punch(JAB_LOAD, between(JAB_LOAD, JAB_OUT, 0.5), JAB_OUT),
    punch(CROSS_LOAD, CROSS_TURN, CROSS_OUT),
    punch(BODY_LOAD, between(BODY_LOAD, BODY_OUT, 0.5), BODY_OUT),
    punch(UPPER_LOAD, UPPER_DRIVE, UPPER_OUT),
    play(G, (REEL, 2, SNAP), (REEL_LOW, 4, SMOOTH), (G, 3, SMOOTH)),
    tipping(),
    play(G, (BANG_OPEN, 2, SMOOTH), (BANG, 2, GATHER), (BANG_OPEN, 2, SNAP)),
    play(G, (SWAT_UP, 2, SNAP), (SWAT_DOWN, 2, SNAP), (CROSS_LOAD, 4, SMOOTH)),
    # Eight of warning, three down, four tugging at the stuck fist, four back.
    play(G, (QUAKE_DIP, 2, SMOOTH), (QUAKE_UP, 4, SMOOTH), (QUAKE_TOP, 2, SMOOTH), (QUAKE_ARC, 1, GATHER), (QUAKE_DOWN, 2, SNAP), (TUG, 2, SMOOTH), (QUAKE_DOWN, 2, SMOOTH), (G, 4, SMOOTH)),
    play(HUNCHED, (TWITCH, 2, SMOOTH), (HUNCHED, 2, SMOOTH)) + play(HUNCHED, (FLEX, 4, SNAP), (FLEX_MORE, 1, SMOOTH), (FLEX, 1, SMOOTH)),
]


def drawing(one):
    """A pose, or a pose with the angle to turn it over by and how high it floats."""
    if isinstance(one, tuple):
        one, angle, lift = one
        turned = drawing(one).rotate(angle, Image.NEAREST, expand=True)
        turned = turned.crop(turned.getbbox())
        fallen = Image.new("RGBA", (CELL, CELL))
        fallen.paste(turned, (MIDDLE - turned.width * 6 // 10, CELL - turned.height - lift))
        return fallen
    canvas = Canvas()
    paint_daniel(canvas, one)
    return Image.fromarray(canvas.rgb)


def sheet():
    picture = Image.new("RGBA", (CELL * max(len(row) for row in ROWS), CELL * len(ROWS)))
    for y, row in enumerate(ROWS):
        for x, one in enumerate(row):
            picture.paste(drawing(one), (x * CELL, y * CELL))
    return picture


if __name__ == "__main__":
    sheet().save(Path(__file__).resolve().parent.parent / "assets/gym/rival.png")
