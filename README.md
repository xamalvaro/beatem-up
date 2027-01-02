# beatem-up

A 2D side-scrolling beat 'em up with Street Fighter style combos, made in Godot 4.8.
A firefighter against zombies, over one long night.

- **Play:** open the project in Godot and press F5. It starts at the beginning of the night street.
- **Test:** `tools/test.sh`
- **Redraw the street:** `tools/draw_street.py`, which paints `assets/street` from the city tiles
- **Redraw the slot machine and the Hydro ray:** `tools/draw_slots.py`
- **Build for the browser:** `tools/build_web.sh`, which writes to `build/web`

Moves and their timing live in `scripts/combat/hero_moves.gd`.
See `PROGRESS.md` for where the project stands and `GLOSSARY.md` for the words used in the code.
