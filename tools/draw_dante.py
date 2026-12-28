#!/usr/bin/env python3
"""Turns the hero's sheets into Dante: white hair, red coat with tails, dark pants, boots.

The jacket and pants layers say which pixels are coat and which are legs, so a new hero
drawing only needs those two layers. Writes to assets/dante, one sheet for each of the
hero's. Run it again after changing a sheet. Needs Pillow.
"""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "assets"
OUT = ASSETS / "dante"
CELL = 32
BLACK, SHIRT, SKIN, GREY = (0, 0, 0, 255), (47, 88, 128, 255), (201, 161, 130, 255), (187, 187, 187, 255)
HAIR, HAIR_SHADE = (226, 230, 238, 255), (160, 168, 190, 255)
COAT, COAT_SHADE = (176, 28, 38, 255), (118, 16, 30, 255)
PANTS, BOOTS = (62, 50, 62, 255), (112, 74, 54, 255)
AXE_REDS = ((188, 27, 27, 255), (120, 16, 16, 255))
STRIPE = (236, 232, 96, 255)
SHEETS = {
    "Player_Concept_3.png": ASSETS / "Don's sprite animation/Player_Concept_3.png",
    "hero_moves.png": ASSETS / "hero/hero_moves.png",
    "spinning_sweep.png": ASSETS / "hero/spinning_sweep.png",
    "parry.png": ASSETS / "hero/parry.png",
    "bandaging.png": ASSETS / "hero/bandaging.png",
    "special_kills.png": ASSETS / "hero/special_kills.png",
}
# The end of the Chief has bigger cells and keeps its layers beside it.
CHIEF_KILL = ASSETS / "chief/finish"
CHIEF_CELL = 64
AROUND = ((1, 0), (-1, 0), (0, 1), (0, -1))


def cell(sheet, row, column, size=CELL):
    return sheet.crop((column * size, row * size, (column + 1) * size, (row + 1) * size))


def inside(image, x, y):
    return 0 <= x < image.width and 0 <= y < image.height


def outlined(image, around=None):
    """Black next to every pixel, or only next to the given colors."""
    result = image.copy()
    before, after = image.load(), result.load()
    for y in range(image.height):
        for x in range(image.width):
            if before[x, y][3] == 0:
                near = [before[x + a, y + b] for a, b in AROUND if inside(image, x + a, y + b)]
                if any(c[3] and c != BLACK and (around is None or c in around) for c in near):
                    after[x, y] = BLACK
    return result


def find_hair(image, wide=3):
    """The solid black patch high up that touches the face most."""
    data = image.load()
    solid = set()
    for y in range(image.height - 1):
        for x in range(image.width - wide + 1):
            patch = [(x + a, y + b) for a in range(wide) for b in range(2)]
            if all(data[spot] == BLACK for spot in patch):
                solid.update(patch)
    patches = []
    while solid:
        stack = [solid.pop()]
        patch = set(stack)
        while stack:
            x, y = stack.pop()
            for a, b in AROUND:
                spot = (x + a, y + b)
                if spot in solid:
                    solid.remove(spot)
                    patch.add(spot)
                    stack.append(spot)
        patches.append(patch)

    top = image.getbbox()[1]

    def score(patch):
        face = sum(1 for x, y in patch for a, b in AROUND if inside(image, x + a, y + b) and data[x + a, y + b] == SKIN)
        return len(patch) + 3 * min(face, 6) - 2 * (sum(y for _, y in patch) / len(patch) - top)
    best = max(patches, key=score, default=set())
    return find_hair(image, 2) if len(best) < 8 and wide > 2 else best


def find_steel(image):
    """The gray of an axe and its streaks, which touches red. His shoes never do."""
    data = image.load()
    gray = {(x, y) for y in range(image.height) for x in range(image.width) if data[x, y] == GREY}
    steel = {(x, y) for x, y in gray if any(
        inside(image, x + a, y + b) and data[x + a, y + b] in AXE_REDS for a in (-1, 0, 1) for b in (-1, 0, 1))}
    stack = list(steel)
    while stack:
        x, y = stack.pop()
        for a, b in AROUND:
            spot = (x + a, y + b)
            if spot in gray and spot not in steel:
                steel.add(spot)
                stack.append(spot)
    return steel


def coat_tails(size, coat, legs, hair):
    """Hangs from the back and the front of the coat when he is upright."""
    layer = Image.new("RGBA", size)
    if not coat or not hair:
        return layer
    top = sum(y for _, y in hair) / len(hair)
    middle = sum(y for _, y in coat) / len(coat)
    if middle - top < 4:
        return layer
    hem = max(y for _, y in coat if sum(1 for _, other in coat if other == y) >= 5)
    center = round(sum(x for x, _ in coat) / len(coat))
    beside = [x for x, y in legs if hem < y <= hem + 11] or [center]
    back = max(min(beside), center - 9) - 3
    front = min(max(beside), center + 6) + 2
    draw = ImageDraw.Draw(layer)
    draw.polygon([(center - 4, hem - 1), (back + 1, hem + 5), (back, hem + 11), (back + 4, hem + 12), (center, hem)], fill=COAT_SHADE)
    draw.polygon([(center + 3, hem - 1), (front - 1, hem + 4), (front, hem + 9), (front - 3, hem + 10), (center, hem)], fill=COAT_SHADE)
    return outlined(layer)


def dress(hero, jacket, pants):
    """One drawing of the hero, dressed as Dante."""
    if hero.getbbox() is None:
        return hero
    coat_data, legs_data, data = jacket.load(), pants.load(), hero.load()
    hair, steel = find_hair(hero), find_steel(hero)
    result = hero.copy()
    out = result.load()
    coat, legs = [], []
    for y in range(hero.height):
        for x in range(hero.width):
            color = data[x, y]
            if legs_data[x, y][3]:
                legs.append((x, y))
            if coat_data[x, y][3]:
                dark = coat_data[x, y] not in (STRIPE, (196, 154, 84, 255))
                out[x, y] = COAT_SHADE if dark else COAT
                coat.append((x, y))
            elif (x, y) in hair:
                out[x, y] = HAIR_SHADE if (x + 2 * y) % 5 == 0 else HAIR
            elif color == GREY and (x, y) not in steel:
                out[x, y] = BOOTS
            elif color == SHIRT:
                out[x, y] = PANTS if legs_data[x, y][3] else COAT
    behind = coat_tails(hero.size, coat, legs, hair)
    behind.alpha_composite(result)
    return outlined(behind, (HAIR, HAIR_SHADE))


def dress_sheet(paths, size):
    """`paths` are the hero, the jacket and the pants."""
    layers = [Image.open(path).convert("RGBA") for path in paths]
    sheet = Image.new("RGBA", layers[0].size)
    for row in range(sheet.height // size):
        for column in range(sheet.width // size):
            hero, jacket, pants = (cell(layer, row, column, size) for layer in layers)
            # Drawings the game never shows have no jacket.
            if jacket.getbbox():
                sheet.paste(dress(hero, jacket, pants), (column * size, row * size))
    return sheet


def main():
    OUT.mkdir(exist_ok=True)
    for name, path in SHEETS.items():
        dress_sheet((path, ASSETS / "armor/jacket" / name, ASSETS / "armor/pants" / name), CELL).save(OUT / name)
    dress_sheet([CHIEF_KILL / name for name in ("hero.png", "jacket.png", "pants.png")], CHIEF_CELL).save(OUT / "chief_kill.png")


if __name__ == "__main__":
    main()
