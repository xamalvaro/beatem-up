# Glossary

- **Tick**: one step of the fight. There are 60 per second. All combat timing is counted in ticks.
- **Cel**: one 32x32 drawing from a sprite sheet, shown for some ticks.
- **Move**: one attack. It has startup (winding up), active (can hit) and recovery (can't act).
- **Normal**: a move from one button, such as the jab.
- **Special**: a move from a motion plus a button, such as the breach shove.
- **Motion**: a stick pattern written in numpad digits facing right. 236 is a quarter circle forward.
- **Chain**: normals that flow into each other when they hit.
- **Cancel**: cutting a move's recovery short to start the next one. Only a hit allows it.
- **Buffer**: remembering a button pressed slightly early.
- **Hitstop**: the short freeze when a hit lands.
- **Stun**: how long a zombie can't act after a hit.
- **Launch**: a hit that sends a zombie into the air.
- **Bowl**: a shoved zombie knocking over the ones behind it.
- **Combo**: hits that land before the zombie recovers.
- **Wind-up**: the warning a zombie gives before it attacks.
- **Lunge**: a zombie throwing itself forward. If it misses, it lies face down for a moment.
- **Grab**: a zombie holding and biting the hero until the player mashes free.
- **Training partner**: a zombie with `fights_back` off, used by the tests.
