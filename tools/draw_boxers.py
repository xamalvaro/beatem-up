#!/usr/bin/env python3
"""Draws the Old Gym's fighters: the zombie with his guard up, and the rival.

The boxer zombie is the common zombie in gym clothes, with copies of its sheets
in the same layout, plus guard.png for what only he does. The rival is made
from the hero's drawings, like the boxers of the intro. Run this again after
changing those sheets. Needs Pillow.
"""
from pathlib import Path

from PIL import Image, ImageDraw

ASSETS = Path(__file__).resolve().parent.parent / "assets"
OUT = ASSETS / "gym"
BODY = ASSETS / "Don's sprite animation/Player_Concept_3.png"
BLACK = (0, 0, 0, 255)
SKIN, SHIRT, SHOE = (201, 161, 130, 255), (47, 88, 128, 255), (187, 187, 187, 255)
DEAD_SKIN, DEAD_SHIRT, DEAD_PANTS = (174, 156, 141, 255), (17, 42, 65, 255), (129, 104, 10, 255)
BLOOD = (135, 5, 5, 255)
CHEST, CHEST_DARK, PANTS = (150, 148, 126, 255), (122, 120, 106, 255), (52, 62, 122, 255)
RED, BLUE = (196, 40, 44, 255), (66, 92, 190, 255)
CELL = 48  # wide cells, so a punch fits
MIDDLE = 20


def glove(image, x, y, colour):
    light = tuple(min(255, c + 60) for c in colour[:3]) + (255,)
    draw = ImageDraw.Draw(image)
    draw.rectangle([x - 2, y - 3, x + 2, y + 3], fill=BLACK)
    draw.rectangle([x - 3, y - 2, x + 3, y + 2], fill=BLACK)
    draw.rectangle([x - 2, y - 2, x + 2, y + 2], fill=colour)
    draw.point([(x - 1, y - 1), (x, y - 1)], fill=light)


def blobs(cell, colour):
    """Groups of touching pixels of one colour."""
    data, seen, found = cell.load(), set(), []
    for start in ((x, y) for y in range(cell.height) for x in range(cell.width)):
        if start in seen or data[start] != colour:
            continue
        group, todo = [], [start]
        seen.add(start)
        while todo:
            x, y = todo.pop()
            group.append((x, y))
            for near in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if near not in seen and 0 <= near[0] < cell.width and 0 <= near[1] < cell.height and data[near] == colour:
                    seen.add(near)
                    todo.append(near)
        found.append(group)
    return found


def centre(points):
    return [sum(p[i] for p in points) / len(points) for i in (0, 1)]


def dress(cell, gloves=RED):
    """Gym clothes for a zombie: bare chest, blue sweatpants, a red headguard and gloves."""
    data = cell.load()
    spots = {c: [(x, y) for y in range(cell.height) for x in range(cell.width) if data[x, y] == c] for c in (DEAD_SHIRT, DEAD_PANTS, BLOOD)}
    hands = []
    if spots[DEAD_SHIRT]:
        cx, cy = centre(spots[DEAD_SHIRT])
        for group in blobs(cell, DEAD_SKIN):
            near_blood = any(data[x + dx, y + dy] == BLOOD for x, y in group for dx in (-1, 0, 1) for dy in (-1, 0, 1)
                             if 0 <= x + dx < cell.width and 0 <= y + dy < cell.height)
            if len(group) < 4 or near_blood and len(group) < 11:
                continue  # the face
            hands.append(max(group, key=lambda p: (p[0] - cx) ** 2 + (p[1] - cy) ** 2))
    head = []
    for x in range(1, cell.width - 1):
        for y in range(1, cell.height - 1):
            around = [data[x + dx, y + dy] for dx in (-1, 0, 1) for dy in (-1, 0, 1)]
            if data[x, y] == BLACK and around.count(BLACK) >= 7 and not any(c in (DEAD_PANTS, (50, 48, 48, 255)) for c in around):
                head.append((x, y))
    swap = {DEAD_SHIRT: CHEST, DEAD_PANTS: PANTS}
    for y in range(cell.height):
        for x in range(cell.width):
            data[x, y] = swap.get(data[x, y], data[x, y])
    for spot in head:
        data[spot] = RED
    for x, y in hands:
        glove(cell, min(max(x, 3), cell.width - 4), min(max(y, 3), cell.height - 4), gloves)
    return cell


def dressed(path, size):
    sheet = Image.open(path).convert("RGBA")
    for y in range(0, sheet.height - size + 1, size):
        for x in range(0, sheet.width - size + 1, size):
            sheet.paste(dress(sheet.crop((x, y, x + size, y + size))), (x, y))
    return sheet


# --- People made from the hero's drawings -------------------------------------

def person(sheets, source, look, gloves=(), lean=0, drop=0, legs=None, arm=None):
    """One drawing. `lean` tilts him from the waist, `drop` bends his knees."""
    name, row, column = source
    body = sheets[name].crop((column * 32, row * 32, column * 32 + 32, row * 32 + 32))
    if legs:
        below = sheets[legs[0]].crop((legs[2] * 32, legs[1] * 32 + 17, legs[2] * 32 + 32, legs[1] * 32 + 32))
        body.paste((0, 0, 0, 0), (0, 17, 32, 32))
        body.paste(below, (0, 17))
    data = body.load()
    flat = row in (6,) and name == "new" and column > 0
    hair = [(x, y) for y in range(1, 9) for x in range(1, 31) if data[x, y] == BLACK and not flat
            and [data[x + dx, y + dy] for dx in (-1, 0, 1) for dy in (-1, 0, 1)].count(BLACK) >= 6]
    top = min((y for y in range(32) for x in range(32) if data[x, y][3]), default=0)
    for y in range(32):
        for x in range(32):
            c = data[x, y]
            if c == SHIRT:
                is_chest = x < 17 if flat else y < 17 + (top > 2) * 2
                data[x, y] = look["skin"] if is_chest else look["pants"]
                if not is_chest and look.get("stripe") and data[x - 1, y] == BLACK:
                    data[x, y] = look["stripe"]
            elif c == SKIN:
                data[x, y] = look["skin"]
    if flat:  # lying down, his head is at the left
        first = min(x for x in range(32) for y in range(32) if data[x, y] == BLACK)
        hair = [(x, y) for x in range(first + 1, first + 7) for y in range(1, 31) if data[x, y] == BLACK
                and [data[x + dx, y + dy] for dx in (-1, 0, 1) for dy in (-1, 0, 1)].count(BLACK) >= 6]
    for x, y in hair:
        if y < top + 6 or flat:
            data[x, y] = look["hair"]
    wide = Image.new("RGBA", (CELL, 32))
    if lean or drop:
        for y in range(31, -1, -1):
            share = max(0.0, (21 - y) / 21)
            line = body.crop((0, y, 32, y + 1))
            shift, down = round(lean * share), drop if y < 20 else 0
            if y + down < 32:
                wide.paste(Image.new("RGBA", (CELL, 1)), (0, y + down)) if down and y < 20 else None
                wide.alpha_composite(line, (MIDDLE - 16 + shift, y + down))
        gloves = [(x + round(lean * (21 - y) / 21), y + drop) for x, y in gloves]
    else:
        wide.alpha_composite(body, (MIDDLE - 16, 0))
    face(wide, look, MIDDLE - 16, lean, drop, top, flat)
    if arm:  # a straight arm the hero has no drawing of
        x, y, w = arm
        draw = ImageDraw.Draw(wide)
        draw.rectangle([x + MIDDLE - 16, y - 2, x + w + MIDDLE - 16, y + 2], fill=BLACK)
        draw.rectangle([x + MIDDLE - 16, y - 1, x + w + MIDDLE - 16, y + 1], fill=look["skin"])
    for x, y in gloves:
        glove(wide, x + MIDDLE - 16, y, look["gloves"])
    tall = Image.new("RGBA", (CELL, CELL))
    tall.paste(wide, (0, CELL - 32))
    return tall


def face(image, look, left, lean, drop, top, flat):
    """A glowing eye on the infected."""
    if not look.get("eye") or flat:
        return
    data = image.load()
    for y in range(top + drop + 3, top + drop + 6):
        row = [x for x in range(left, CELL - 1) if data[x, y] == look["skin"]]
        if row:
            x = max(x for x in row if x < min(row) + 5)
            data[x, y] = look["eye"]
            return


DEAD = {"skin": CHEST, "pants": PANTS, "hair": RED, "gloves": RED, "eye": (255, 236, 120, 255)}
RIVAL = {"skin": (132, 160, 116, 255), "pants": (176, 38, 46, 255), "stripe": (232, 200, 110, 255), "hair": (214, 168, 70, 255),
         "gloves": BLUE, "eye": (150, 255, 90, 255)}

# Each row: drawings as (source, gloves, lean, drop, legs).
UP = ((23, 7), (18, 9))  # both gloves in front of his face
GUARD_ROWS = [
    # 0 standing, 1 walking, 2 blocking
    [(("new", 0, 0), UP, 1, 1), (("new", 0, 0), UP, 1, 2), (("new", 0, 0), UP, 1, 1), (("new", 0, 0), UP, 2, 2)],
    [(("new", 0, 0), UP, 1, 0, ("body", 9, c)) for c in (4, 5, 6, 7, 8, 9)],
    [(("new", 0, 0), ((21, 7), (17, 8)), -3, 1), (("new", 0, 0), ((22, 7), (17, 9)), -1, 1)],
    # 3 the punch: fist drawn far back, then a straight right
    [(("new", 1, 1), ((22, 12), (11, 14)), -1, 0), (("new", 1, 1), ((23, 15), (7, 12)), -3, 0), (("new", 1, 1), ((23, 15), (6, 11)), -4, 0),
     (("new", 1, 2), ((28, 10),), 2, 0), (("new", 1, 3), ((30, 10),), 2, 0), (("new", 1, 4), ((27, 11), (20, 14)), 2, 0), (("new", 1, 4), ((24, 15), (18, 16)), 1, 1)],
]
LOOSE = ((23, 7), (14, 12))
RIVAL_ROWS = [
    # 0 bouncing
    [(("new", 0, 0), LOOSE, 0, 0), (("new", 0, 0), LOOSE, 0, 1), (("new", 0, 0), LOOSE, 1, 0), (("new", 0, 0), LOOSE, 1, 1)],
    # 1 shuffling
    [(("new", 0, 0), LOOSE, 1, 0, ("new", 3, 2)), (("new", 0, 0), LOOSE, 1, 1), (("new", 0, 0), LOOSE, 1, 0, ("new", 1, 2)), (("new", 0, 0), LOOSE, 1, 0)],
    # 2 slipping: leaning back out of reach, then ducking under and in
    [(("new", 0, 0), LOOSE, -5, 1), (("new", 0, 0), ((21, 9), (13, 13)), -9, 2), (("new", 2, 1), ((21, 11), (14, 17)), -3, 3), (("new", 2, 1), ((20, 13), (11, 18)), 2, 4)],
    # 3 jab
    [(("new", 0, 1), ((20, 9), (14, 13)), -2, 0), (("new", 0, 1), ((19, 9), (14, 13)), -3, 0), (("new", 0, 2), ((29, 8), (14, 12)), 1, 0), (("new", 0, 3), ((25, 8), (14, 13)), 0, 0)],
    # 4 cross
    [(("new", 1, 1), ((22, 9), (11, 14)), -2, 0), (("new", 1, 1), ((22, 10), (8, 12)), -4, 0), (("new", 1, 2), ((28, 10),), 2, 0), (("new", 1, 3), ((30, 10),), 3, 0), (("new", 1, 4), ((27, 11), (20, 14)), 1, 0)],
    # 5 body blow, from a crouch
    [(("new", 2, 1), ((21, 12), (11, 18)), 0, 2), (("new", 2, 1), ((21, 12), (8, 19)), -2, 4), (("new", 2, 1), ((31, 16), (20, 13)), 3, 4, None, (18, 20, 10)), (("new", 2, 1), ((28, 16), (20, 13)), 2, 3, None, (17, 19, 8))],
    # 6 uppercut
    [(("new", 2, 1), ((22, 11), (12, 19)), 0, 2), (("new", 2, 1), ((22, 12), (9, 21)), -2, 5), (("new", 2, 2), ((26, 6),), 0, 0), (("new", 2, 3), ((23, 3), (20, 12)), 0, 0), (("new", 2, 4), ((21, 6), (18, 12)), 0, 0)],
    # 7 hit, staggering, dizzy
    [(("new", 5, 0), ((7, 14), (21, 13)), -3, 0), (("new", 5, 0), ((7, 14), (21, 13)), -6, 1), (("new", 5, 0), ((7, 17), (21, 17)), -2, 1),
     (("new", 5, 0), ((7, 18), (21, 18)), 1, 2), (("new", 5, 0), ((7, 18), (21, 18)), 4, 2), (("new", 5, 0), ((7, 18), (21, 18)), 1, 1)],
    # 8 going down
    [(("new", 6, 0), ((7, 14), (21, 13)), -6, 1), (("new", 6, 1), ((5, 20), (15, 11)), 0, 0), (("new", 6, 2), ((17, 28),), 0, 0), (("new", 6, 3), ((16, 28),), 0, 0)],
    # 9 banging his gloves together: he has seen that move before
    [(("new", 0, 0), ((21, 11), (15, 11)), 0, 0), (("new", 0, 0), ((19, 11), (16, 11)), 1, 1)],
]


def sheet_of(rows, look, sheets):
    sheet = Image.new("RGBA", (CELL * max(map(len, rows)), CELL * len(rows)))
    for y, row in enumerate(rows):
        for x, (source, gloves, lean, drop, *more) in enumerate(row):
            sheet.paste(person(sheets, source, look, gloves, lean, drop, *more), (x * CELL, y * CELL))
    return sheet


def main():
    OUT.mkdir(exist_ok=True)
    zombie = ASSETS / "zombie"
    for path, name, size in ((ASSETS / "Don's sprite animation/zombie1_1.png", "boxer1_1", 32), (zombie / "zombie_moves.png", "boxer_moves", 32),
                             (zombie / "zombie_cut.png", "boxer_cut", 64), (zombie / "special_kills.png", "boxer_special_kills", 32)):
        dressed(path, size).save(OUT / f"{name}.png")
    sheets = {"new": Image.open(ASSETS / "hero/hero_moves.png").convert("RGBA"), "body": Image.open(BODY).convert("RGBA")}
    sheet_of(GUARD_ROWS, DEAD, sheets).save(OUT / "boxer_guard.png")
    sheet_of(RIVAL_ROWS, RIVAL, sheets).save(OUT / "rival.png")


if __name__ == "__main__":
    main()
