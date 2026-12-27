# Coding standards

- Everything that affects a fight's outcome goes through `Arena.step()`. No timers, `await`, physics engine or `randf()` in there, so tests can replay exact inputs.
- Combat timing is in whole ticks, never seconds.
- Move data lives in `hero_moves.gd`. Tuning a move must not need changes anywhere else.
- Type every variable, parameter and return value.
- Every new move or chain gets a line in `tests/run_tests.gd`, checked facing both ways.
- Use the words in `GLOSSARY.md`.
