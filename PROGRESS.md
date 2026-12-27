# Progress

## Now
- Runs in: Claude Projects
- In progress: step 1, movement and combat core (PR open)
- Next up: step 2, zombies that fight back (reactions, grabs, taking turns)
- Then: step 3, the axe. Step 4, the night street, waves, health bar and end screens.
- Final polish: not yet
- Scope: https://claude.ai/artifact/Q39274NZE4pncKSpULsE9Y

## Log (newest first)
### 2026-12-27: Movement and combat core
- Done: rebuilt the hero as a tick-based fighter with motions, chains, cancels, buffering and hitstop. Added a practice street and a browser build. Removed the old player, zombie, inventory and level code (still in git history).
- Added beyond the scope page: jab, cross and uppercut from the new hero drawings Alvaro liked, so S now starts with a jab and the uppercut can launch.
- Merge danger: two-way door. It replaces all game code, but the old version stays in git history.
- Evidence: `tools/test.sh` plays every move, chain and special facing both ways. A fresh review found 7 problems (blocked presses, wrong facing, walking through zombies, extra air jump, repeated bowling hits, a test gap, chains on a miss); all fixed, each with a check.
- Notes: the struggle and item art is kept for steps 2 and 3.
