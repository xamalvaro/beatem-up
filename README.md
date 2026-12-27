# beatem-up

A 2D side-scrolling beat 'em up with Street Fighter style combos, made in Godot 4.7.
A firefighter against zombies, over one long night.

- **Play:** open the project in Godot and press F5. It starts on a practice street.
- **Test:** `godot --headless --path . --script tests/run_tests.gd` (run `godot --headless --path . --import` once first)
- **Build for the browser:** `tools/build_web.sh`, which writes to `build/web`

Moves and their timing live in `scripts/combat/hero_moves.gd`.
See `PROGRESS.md` for where the project stands and `GLOSSARY.md` for the words used in the code.
