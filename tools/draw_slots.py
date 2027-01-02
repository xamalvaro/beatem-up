#!/usr/bin/env python3
"""Draws the slot machine, its reel symbols and signs, and the Hydro ray.

Writes assets/slots, and the ray's sheets in assets/guns: the gun in his hands
at every angle, drawing it, its holster, its pickup and its charge icon.
Run it again after changing something below. Needs Pillow.
"""
from pathlib import Path
from PIL import Image, ImageDraw

from draw_street import FONT

GAME = Path(__file__).resolve().parent.parent / "assets"
OUT, GUNS = GAME / "slots", GAME / "guns"
INK = (14, 9, 26, 255)
RED, RED_D, RED_L = (206, 44, 48, 255), (138, 24, 44, 255), (246, 96, 78, 255)
BRASS, BRASS_D, BRASS_L = (230, 184, 92, 255), (160, 108, 52, 255), (255, 232, 160, 255)
STEEL, STEEL_D = (150, 158, 186, 255), (78, 84, 114, 255)
CYAN, CYAN_D, WHITE = (92, 226, 255, 255), (28, 122, 190, 255), (240, 252, 255, 255)
CREAM, CREAM_D = (250, 238, 208, 255), (214, 190, 150, 255)


def new(w, h):
    im = Image.new("RGBA", (w, h))
    return im, ImageDraw.Draw(im)


def box(d, x, y, w, h, c):
    d.rectangle([x, y, x + w - 1, y + h - 1], fill=c)


def outline(im):
    """One dark pixel around everything, like the game's other pickups."""
    out = Image.new("RGBA", im.size)
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        shadow = Image.new("RGBA", im.size)
        shadow.paste(INK, (dx, dy), im.getchannel("A"))
        out.alpha_composite(shadow)
    out.alpha_composite(im)
    return out


def grid(rows, colors):
    im, d = new(len(rows[0]) + 2, len(rows) + 2)
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c != ".":
                d.point((x + 1, y + 1), fill=colors[c])
    return outline(im)


# The Hydro ray: a brass fire nozzle on a glass water tank. Ours, not a copy.
PAL = {"b": BRASS, "B": BRASS_D, "l": BRASS_L, "c": CYAN, "C": CYAN_D, "w": WHITE, "r": RED, "R": RED_D, "s": STEEL, "S": STEEL_D}
RAY = grid([
    "......sss...................",
    ".....sSSSs..................",
    "...cccccccc.................",
    "..cwwccccccc.............bb.",
    ".cwwcccccCCCbbbb........blb.",
    ".cwcccccCCCClllllllllllblbbc",
    ".cccccccCCCCbbbbbbbbbbbbbbcw",
    ".ccccccCCCCCbBBBBBBBBBBBBbbc",
    "..cccCCCCCCsBBBB..cC....BBb.",
    "...CCCCCCCsss.....cC.....BB.",
    "......RrrSSSsss..cC.........",
    "......Rrr..s..scc...........",
    ".....Rrrr..ss.s.............",
    ".....Rrr....sss.............",
    "....Rrrr....................",
    "....RRRR....................",
], PAL)
RAY_HELD = grid([
    ".ccc.......",
    "cwcCb....b.",
    "ccCClllllbc",
    "cCCCBBBBBbc",
    ".CrS.....B.",
    "..r........",
], PAL)

FACE = grid([
    "...kkkkkkkk...", "..kkkkkkkkkk..", ".kkkkkkkrkkkk.", ".kkfffkkkffrk.", ".kffffffffrrk.",
    ".ffffffffffrf.", "ffooofffooofff", "ffoyofffoyofff", "ffooofffooofFf", ".fffffnnffffF.",
    ".ffffffffffFF.", ".ffmmmmmmmmF..", ".ffmtmtmtmmF..", "..fmmmmmmrF...", "...ffffffrr...", "....FFFF.r....",
], {"k": (26, 24, 36, 255), "f": (172, 180, 150, 255), "F": (124, 132, 110, 255), "o": (40, 20, 34, 255), "y": (255, 220, 70, 255),
    "n": (90, 84, 80, 255), "m": (70, 16, 28, 255), "t": (236, 230, 206, 255), "r": (196, 24, 32, 255)})

# Reel symbols, 32x24 each, in the order the page uses.
NAMES = ["bullets", "handgun", "axe", "rifle", "jacket", "zombie", "ray"]
sheet, _ = new(32 * len(NAMES), 24)


def put(i, im, dx=0, dy=0):
    bb = im.getbbox()
    im = im.crop(bb)
    sheet.alpha_composite(im, (i * 32 + (32 - im.width) // 2 + dx, (24 - im.height) // 2 + dy))


icons = Image.open(GAME / "guns/bullet_icons.png").convert("RGBA")
shell = icons.crop((16, 0, 32, 16))
shell = shell.crop(shell.getbbox())
trio, _ = new(shell.width * 3 - 2, shell.height + 2)
for k, drop in enumerate((2, 0, 2)):
    trio.alpha_composite(shell, (k * (shell.width - 1), drop))
put(0, trio)
guns = Image.open(GAME / "guns/pickups.png").convert("RGBA")
put(1, guns.crop((0, 0, 32, 16)))
put(2, Image.open(GAME / "item animations/FiremanAxe.png").convert("RGBA").crop((0, 0, 32, 23)))
put(3, guns.crop((32, 0, 64, 16)))
put(4, Image.open(GAME / "armor/jacket.png").convert("RGBA"))
put(5, FACE)
put(6, RAY)
sheet.save(OUT / "symbols.png")

# The machine close up. The page draws the reels, lever, light and words on top.
W, H = 164, 158
im, d = new(W, H)
def plate(x, y, w, h, c, hi, lo):
    box(d, x - 1, y - 1, w + 2, h + 2, INK)
    box(d, x, y, w, h, c)
    box(d, x, y, w, 1, hi); box(d, x, y, 1, h, hi)
    box(d, x, y + h - 1, w, 1, lo); box(d, x + w - 1, y, 1, h, lo)
for i in range(6):                                  # rounded crown
    box(d, 8 + 6 - i, i, 136 - 12 + 2 * i, 1, INK if i == 0 else RED_L if i == 1 else RED)
plate(4, 6, 144, 28, RED, RED_L, RED_D)
box(d, 9, 9, 134, 22, INK); box(d, 10, 10, 132, 20, (40, 18, 52, 255))
for x in range(12, 142, 8):                          # bulbs round the sign
    for y in (10, 28):
        box(d, x, y, 2, 2, BRASS_L)
plate(1, 35, 150, 104, RED, RED_L, RED_D)
for x in (5, 145):                                   # hazard stripes down the sides
    for y in range(38, 136):
        box(d, x - 1, y, 3, 1, BRASS if (y // 5) % 2 else INK)
plate(12, 40, 128, 58, BRASS, BRASS_L, BRASS_D)
for x, y in ((14, 42), (136, 42), (14, 94), (136, 94)):
    box(d, x, y, 2, 2, BRASS_D)
for k in range(3):                                   # windows at 18, 58, 98
    box(d, 17 + 40 * k, 44, 38, 50, INK)
plate(12, 103, 128, 30, (44, 28, 58, 255), (84, 60, 100, 255), INK)
plate(6, 140, 140, 17, RED_D, RED, INK)              # coin tray
box(d, 34, 143, 84, 10, INK); box(d, 36, 149, 80, 4, STEEL_D); box(d, 36, 149, 80, 1, STEEL)
box(d, 151, 72, 9, 18, INK); box(d, 152, 73, 7, 16, STEEL_D); box(d, 152, 73, 7, 2, STEEL)  # lever socket
im.save(OUT / "machine.png")

# The same machine in a room: 38 tall, a little more than the hero.
im, d = new(30, 46)
box(d, 11, 0, 6, 5, INK); box(d, 12, 1, 4, 4, RED_L)
box(d, 2, 4, 24, 42, INK); box(d, 3, 5, 22, 40, RED); box(d, 3, 5, 22, 1, RED_L); box(d, 24, 6, 1, 39, RED_D)
box(d, 4, 7, 20, 6, (40, 18, 52, 255))
for x in range(6, 22, 2):
    box(d, x, 9, 1, 2, CYAN)
box(d, 4, 15, 20, 11, BRASS)
for k in range(3):
    box(d, 5 + 6 * k + (k > 0), 17, 5, 7, CREAM)
    box(d, 6 + 6 * k + (k > 0), 19, 3, 3, (RED, CYAN_D, BRASS_D)[k])
box(d, 5, 28, 18, 5, (44, 28, 58, 255)); box(d, 7, 30, 4, 1, BRASS_L); box(d, 16, 29, 5, 3, BRASS)
box(d, 5, 36, 18, 5, INK); box(d, 6, 39, 16, 1, STEEL)
box(d, 26, 22, 3, 6, INK); box(d, 27, 12, 1, 12, STEEL); box(d, 26, 10, 3, 3, RED_L)
low = im.crop((0, 36, 30, 46))                        # a bit shorter, to fit the room
im.paste(low, (0, 33)); im = im.crop((0, 0, 30, 43))
im.save(OUT / "machine_in_room.png")


# The words in the sign on top, one under the other: lit by the page that shows them.
SIGNS = ["FIVE ALARM", "WINNER!", "JACKPOT!", "AMBUSH!"]
FONT["J"] = "001001001101010"
im, d = new(132, 20 * len(SIGNS))
for row, words in enumerate(SIGNS):
    left = (132 - (len(words) * 8 - 2)) // 2
    for i, letter in enumerate(words):
        for dot, filled in enumerate(FONT[letter]):
            if filled == "1":
                box(d, left + i * 8 + dot % 3 * 2, row * 20 + 5 + dot // 3 * 2, 2, 2, (255, 255, 255, 255))
im.save(OUT / "signs.png")

# The ray in his hands. Same places as the handgun: where its barrel ends, seen
# from his feet, for each step from straight down to straight up.
CELL = 64
DEGREES = [-90, -68, -45, -18, 0, 10, 45, 75, 90]
BARREL = [(1, -7), (2, -8), (9, -12), (13, -23), (13, -26), (13, -27), (8, -34), (0, -34), (-2, -36)]


def turned(degrees):
    """The ray turned to the nearest eighth, kept sharp."""
    canvas = Image.new("RGBA", (25, 25))
    canvas.alpha_composite(RAY_HELD, (12 - RAY_HELD.width // 2, 12 - 3))
    eighth = round(degrees / 45)
    return canvas.rotate(eighth * 45, Image.NEAREST)


def hold(sheet, column, x, y, degrees):
    sheet.alpha_composite(turned(degrees), (column * CELL + round(x) - 12, round(y) - 12))


sheet = Image.new("RGBA", (12 * CELL, CELL))
for i, degrees in enumerate(DEGREES):
    step = i - 4
    hold(sheet, step if step >= 0 else 7 - step, 32 + BARREL[i][0] - 2 * (abs(degrees) < 60), 64 + BARREL[i][1], degrees)
sheet.save(GUNS / "ray.png")

handgun_draw = Image.open(GUNS / "handgun_draw.png").convert("RGBA")
SKIN = {(207, 160, 128), (206, 160, 128)}
sheet = Image.new("RGBA", handgun_draw.size)
for column, degrees in ((1, 0), (2, -90), (3, 0)):
    cell = handgun_draw.crop((column * CELL, 0, (column + 1) * CELL, CELL))
    gun = [(x, y) for x in range(CELL) for y in range(CELL) if cell.getpixel((x, y))[3] and max(cell.getpixel((x, y))[:3]) - min(cell.getpixel((x, y))[:3]) < 30]
    hand = cell.copy()
    for at in gun:
        hand.putpixel(at, (0, 0, 0, 0))
    sheet.alpha_composite(hand, (column * CELL, 0))
    xs, ys = [x for x, _ in gun], [y for _, y in gun]
    hold(sheet, column, (min(xs) + max(xs)) / 2 + 1, (min(ys) + max(ys)) / 2, degrees)
sheet.save(GUNS / "ray_draw.png")

# The holsters with the ray in them: the metal turns to water and brass.
holsters = Image.open(GUNS / "holsters.png").convert("RGBA")
for x in range(holsters.width):
    for y in range(16):
        r, g, b, a = holsters.getpixel((x, y))
        if a and max(r, g, b) - min(r, g, b) < 30 and max(r, g, b) > 30:
            holsters.putpixel((x, y), CYAN if r > 120 else CYAN_D)
holsters.save(GUNS / "ray_holsters.png")

RAY_SMALL = grid([
    "....ss........",
    "..cccc......b.",
    ".cwwccc....blb",
    ".cwccCClllllbc",
    ".cccCCCbbbbbbw",
    "..cCCC.BBBBBbc",
    "...RrsS....BB.",
    "...Rr.s.......",
    "..Rrr.........",
], PAL)
pickups = Image.open(GUNS / "pickups.png").convert("RGBA").crop((0, 0, 96, 16))
wider = Image.new("RGBA", (128, 16))
wider.alpha_composite(pickups)
wider.alpha_composite(RAY_SMALL, (96, 0))
wider.save(GUNS / "pickups.png")

icons = Image.open(GUNS / "bullet_icons.png").convert("RGBA").crop((0, 0, 48, 16))
wider = Image.new("RGBA", (64, 16))
wider.alpha_composite(icons)
wider.alpha_composite(grid(["..cc..", ".cwcc.", "cwcccC", "cwcccC", "ccccCC", "cccCCC", ".CCCC."], PAL), (48, 3))
wider.save(GUNS / "bullet_icons.png")
