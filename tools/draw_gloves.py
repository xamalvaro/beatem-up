#!/usr/bin/env python3
"""Draws the boxing gloves over every drawing of the hero, and the pair he finds.

In each frame it looks for bare skin that isn't his face, and turns the end of
each arm into a red glove. Writes assets/armor/gloves. Needs Pillow.
"""
from pathlib import Path

from PIL import Image, ImageDraw

ASSETS = Path(__file__).resolve().parent.parent / "assets"
OUT = ASSETS / "armor/gloves"
SKIN, HAIR = (201, 161, 130), (0, 0, 0)
GLOVE, SHINE, DARK, CUFF = (204, 38, 44), (246, 120, 108), (138, 20, 38), (236, 226, 200)
# The sheet and the size of one drawing on it.
SHEETS = {
    "Don's sprite animation/Player_Concept_3.png": 32, "hero/hero_moves.png": 32, "hero/spinning_sweep.png": 32,
    "hero/parry.png": 32, "hero/bandaging.png": 32, "hero/special_kills.png": 32, "hero/aim.png": 32,
    "axe/axe_whirlwind.png": 64, "axe/falling_chop.png": 64, "axe/swings.png": 36,
    "guns/handgun_hit.png": 64, "guns/rifle_hit.png": 64}
NEAR = ((1, 0), (-1, 0), (0, 1), (0, -1))


def blobs(spots):
    """Groups of skin that touch."""
    left = set(spots)
    while left:
        todo = [left.pop()]
        blob = set(todo)
        while todo:
            x, y = todo.pop()
            for dx in (-1, 0, 1):
                for dy in (-1, 0, 1):
                    at = (x + dx, y + dy)
                    if at in left:
                        left.remove(at)
                        blob.add(at)
                        todo.append(at)
        yield blob


def glove_frame(art, out, left, top, size):
    def at(x, y):
        return art.getpixel((left + x, top + y)) if 0 <= x < size and 0 <= y < size else (0, 0, 0, 0)

    solid = [(x, y) for x in range(size) for y in range(size) if at(x, y)[3] > 128]
    if not solid:
        return
    skin = {s for s in solid if at(*s)[:3] == SKIN}
    shirt = {s for s in solid if at(*s)[2] > at(*s)[0] + 40}
    every = list(blobs(skin))
    faces = [blob for blob in every if is_face(blob, at, size)]
    for blob in every:
        # His throat shows in the collar, just below the face.
        is_throat = len(blob) <= 9 and any(abs(x - a) + abs(y - b) <= 3 for x, y in blob for face in faces for a, b in face)
        if len(blob) < 3 or blob in faces or is_throat:
            continue
        # The hand is what lies furthest from the sleeve, along the arm.
        far = {s: 0 for s in blob if any((s[0] + dx, s[1] + dy) in shirt for dx, dy in NEAR)}
        if not far:
            far = {s: min((abs(s[0] - b[0]) + abs(s[1] - b[1]) for b in shirt), default=0) for s in blob}
        else:
            edge = list(far)
            while edge:
                following = []
                for x, y in edge:
                    for dx, dy in NEAR:
                        near = (x + dx, y + dy)
                        if near in blob and near not in far:
                            far[near] = far[x, y] + 1
                            following.append(near)
                edge = following
        tip = max(blob, key=lambda s: (far.get(s, 0), -s[1]))
        hand = {s for s in blob if max(abs(s[0] - tip[0]), abs(s[1] - tip[1])) <= 3}
        # Gloves are fatter than hands: they also cover the black edge around them.
        fat = {(x + dx, y + dy) for x, y in hand for dx, dy in NEAR}
        fat = {s for s in fat if s not in skin and at(*s)[:3] == HAIR and at(*s)[3] > 128 and 0 < s[0] < size - 1}
        ring = {(x + dx, y + dy) for x, y in fat | hand for dx, dy in NEAR} - fat - hand
        for x, y in ring:
            if 0 <= x < size and 0 <= y < size and at(x, y)[3] < 128:
                out.putpixel((left + x, top + y), (0, 0, 0, 255))
        for x, y in fat | hand:
            out.putpixel((left + x, top + y), (*GLOVE, 255))
        ys = [y for _, y in hand]
        xs = [x for x, _ in hand]
        for x, y in fat | hand:
            if y == min(ys) and x < max(xs):
                out.putpixel((left + x, top + y), (*SHINE, 255))
            elif y >= max(ys) + 1:
                out.putpixel((left + x, top + y), (*DARK, 255))


def is_face(blob, at, size):
    """His face has hair right above it, or behind it when he lies down."""
    width = max(x for x, _ in blob) - min(x for x, _ in blob)
    dark = sum(1 for x, y in blob for dx in (-2, -1, 0, 1, 2) for dy in (-2, -1, 0, 1, 2) if at(x + dx, y + dy)[:3] == HAIR and at(x + dx, y + dy)[3] > 128)
    thick = sum(1 for s in {(x + dx, y + dy) for x, y in blob for dx in range(-4, 5) for dy in range(-4, 5)}
                if all(at(s[0] + i, s[1] + j)[:3] == HAIR and at(s[0] + i, s[1] + j)[3] > 128 for i in (0, 1) for j in (0, 1)))
    return thick >= 6 and width <= 8 and dark > 0


def pair():
    """The gloves on the floor, tied together."""
    picture = Image.new("RGBA", (16, 16))
    draw = ImageDraw.Draw(picture)
    draw.arc((4, 0, 11, 7), 180, 360, fill=CUFF)
    for x in (0, 8):
        draw.rounded_rectangle((x, 5, x + 7, 15), 2, fill=(0, 0, 0))
        draw.rectangle((x + 1, 8, x + 6, 14), fill=GLOVE)
        draw.rectangle((x + 2, 4, x + 5, 7), fill=CUFF)
        draw.line((x + 2, 9, x + 2, 11), fill=SHINE)
        draw.line((x + 1, 14, x + 6, 14), fill=DARK)
    return picture


def main():
    OUT.mkdir(exist_ok=True)
    for name, size in SHEETS.items():
        art = Image.open(ASSETS / name).convert("RGBA")
        out = Image.new("RGBA", art.size)
        for top in range(0, art.height - size + 1, size):
            for left in range(0, art.width - size + 1, size):
                glove_frame(art, out, left, top, size)
        out.save(OUT / Path(name).name)
    pair().save(ASSETS / "armor/gloves.png")


if __name__ == "__main__":
    main()
