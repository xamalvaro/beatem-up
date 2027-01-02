# Progress

## Now
- Runs in: Claude Projects
- In progress: the Old Gym. Next: level 3, the Hospital
- Not picked yet from the QA sweep: KICK! prompt without a button
- Later, not started: a point counter and slot machine (mock-ups first), puzzles, and training, endless and story modes
- Test shortcuts to remove before a release: P (`test_trader`), O (`test_chief`), G (`test_gate`), K (`test_rival`), C (`test_coach`, the other scene each time) and L (slot machine)
- Final polish: not yet
- Scope: https://claude.ai/artifact/Q39274NZE4pncKSpULsE9Y

## Log (newest first)
### 2027-01-02: The old coach and the KO Meter
- Done: one gym room in a hundred has an old coach. E gives up all weapons and armor for his green gloves, and one of two scenes makes the hero a boxer for the rest of the run: the ten count, or the morning run. He has his own chains, three specials and, with a full KO Meter, three knockouts. They are in the move list (only while he has the gloves), the bag and the weapon bar. `tools/draw_coach.py` and `tools/draw_coach_scenes.py` draw it all.
- Chosen by Alvaro: the KO Meter, only good boxing fills it, both scenes, and no name: it is only a nod.
- Chosen by Claude: a knockout takes an eighth of a boss's health at any time, a miss keeps half of the meter, and his air punch is weak.
- Evidence: `tools/test.sh`. In a simulation of the gym's waves, 12 runs each: one button never won, random pressing won 2 and never got a knockout, mixed combos won 11 to 12. Not tried by hand or with a gamepad yet.
- Merge danger: two-way door. It adds to the rooms, the hero and the screens, and changes no existing move.
### 2027-01-01: Rooms, slot machines and boxing gloves in the Old Gym
- Done: three rooms (showers, juice bar, the Doc's office), slot machines in the last two, and boxing gloves he wears. At the locked gate he says that the Doc's notes must still be in the gym. K and G keep the gear and points he has.
- Decided by Alvaro: rooms, slot machines and the gloves; gloves that make parries better, from three options, with "durability of 7 uses"; a story hint about the notes. Approved on video: "looks good to me".
- Chosen by Claude: the three rooms, the gloves always in one of them, 20 damage for each parry, a parry window of 16 ticks instead of 10, and the lines at the gate. The search spot beside the office door moved to a bin.
- Fixed after the browser check: Daniel learned the gloves hitting back as a move without a name. Now he ignores it.
- Evidence: `tools/test.sh`, 3029 checks, 0 failed. Random pressing with parries won 4 of 24 against a crowd with the gloves and 3 of 24 without, and 0 and 1 of 24 against Daniel.
- Not done: a hand-played run, a real gamepad.
- Merge danger: two-way door.
### 2027-01-01: The Doc calls after Daniel
- Done: once Daniel is gone, the phone by the ring rings. The Doc says every fighter was a test and that he is at the Hospital. It can be tapped through or skipped. In every scene inside a level, a tap now only counts after half a second without presses, so mashing on from the fight no longer rushes the lines. Then the level ends.
- Decided by Alvaro: the call, from three ideas, as "just a text bubble". Approved on video: "add it please". The lines are Claude's.
- Evidence: `tools/test.sh`, 2944 checks, 0 failed.
- Merge danger: two-way door.
- Not done: a hand-played run, a real gamepad.
### 2027-01-01: The Doc's torn chart opens the gate
- Done: after the last wave of the Old Gym a gate closes off the ring. He finds both halves of the Doc's training chart, then hangs up the plates it shows for him and for Daniel. The chart is also the record of the Doc's vitamin test. For testing, G goes straight to the gate.
- Decided by Alvaro: a puzzle with weights that lift a gate. A first version, three plates that add up to a number, was built and rejected on video. The chart replaced it, then had to be "a bit more difficult to find". Approved on video: "yes add it".
- Chosen by Claude: the twelve spots and their clues, two plates for each name, wrong plates fall off and bring two zombies, two spots with a zombie, a glow after 90 seconds, and the Doc's notes.
- Evidence: `tools/test.sh` searches every spot, and plays right, wrong and interrupted tries.
- Not done: a hand-played run, a real gamepad.
- Merge danger: two-way door.
### 2027-01-01: His old boxing moves
- Done: the Weave, the Flurry and the Haymaker, each with a finisher, all with new drawings and old red gloves. The first three waves of the Old Gym teach one each, and the fourth is for trying them before Daniel. They have a page in the move list and stay with him on another try and in later levels.
- Decided by Alvaro: old boxing moves, from three options. The first version was "a little too similar to the ones we have previously", so each one now does something brand new, also from three options. Approved on video: "i like it, add it to the game".
- Chosen by Claude: the buttons, bare hands only, the order they are taught in, and the coach's lines on the cards.
- Evidence: `tools/test.sh`. In simulated fights with a hard crowd, pressing at random won 2 of 48 with them and 6 of 48 without. Repeating any one of them won 0 of 12.
- Not done: a hand-played run, a real gamepad.
- Merge danger: two-way door.
### 2027-01-01: Old Gym, first part (not finished)
- Done: the gym, the Boxer zombie with his guard up, and the rival who reads the hero's habits. `Level.old_gym()` plays from the lockers to the ring. Winning level 1 leads there, with everything he carries, his points and his specials. For testing, K goes straight to Daniel from anywhere.
- Decided by Alvaro: the rival, the Boxer, a puzzle with weights that lift a gate, and his old boxing moves as the new moves, each from three options.
- Decided by Alvaro: the rival is called Daniel, looks like a mutant, parries moves he knows, only staggers when parried, and has an earthquake attack that only a parry stops. They talk before the fight.
- Chosen by Claude: he reads a move after 2 hits in his last 7, the earthquake comes at each quarter of health lost and in his normal order, one-hit kills work only while his fist is stuck, and he gets faster at half health.
- Evidence: `tools/test.sh`. In simulated fights with the rival, repeating one move without parrying never won, nor did pressing at random (0 of 24). Mixing moves won 1 to 5 of 12, and 5 to 12 of 12 with some parries.
- Not done: the new moves, the puzzle, a scene after the rival, a hand-played run.
- Merge danger: two-way door.
### 2027-01-01: The Doc enters the story
- Decided by Alvaro: the villain of the whole story is the hero's old boxing doctor, whose "vitamins" made the hero immune.
- Intro: the Doc hands him a green vial before the fight, watches it with his notes, and walks out calmly while the ring burns.
- Ending of level 1: after the Chief, the hero finds a vial with the label "Doc's Vitamins". The words and the look are Claude's, approved by Alvaro on video.
- Scenes inside a level share `StreetScene`. `ChiefEntrance` and `VialScene` are built on it.
- Merge danger: two-way door, only scenes.

### 2027-01-01: Chief fight fixes
- Reported by Alvaro after a full game: the entrance scene was skipped, the hose animation got cut off, and "make the parry only stagger the boss".
- Entrance: it always played on the first meeting, in full games with real button presses, but not on another try after a loss, and mashing rushed through its lines. Now it plays on every try, a line stays for over a second, and skipping takes a longer hold. Which of these Alvaro hit isn't known.
- Hose: nothing was drawn between tearing it off and holding it. Now it comes off the hydrant, goes over his head and cracks on the street.
- Parry: a stagger of 34 ticks (50 with the hose) instead of a stun of 60 to 150. Alvaro picked "Make him run into the wall": a charge that misses ends at the wall and stuns him for 110 ticks, the only opening for one-hit kills.
- Simulated, 12 fights each: random pressing and S S D never win, a player who answers 60% of his attacks wins 11, 90% wins 12. The fight takes about 70 to 95 seconds.
- Merge danger: two-way door, numbers in `chief.gd`.
### 2027-01-01: Bandages in the drugstore
- Done: the first piece he searches in the drugstore always holds a bandage, and each of the others has a 5% chance of one. It goes straight into the bag.
- Decided by Alvaro, who called it the hospital building. Claude's reading: the drugstore, with the green cross. It is open in about half of the blocks.
- Evidence: a test starts with each of the three pieces, and counts the 5% over 2,000 runs. In 24 simulated runs of level 1, random pressing still won 0, and S S D won 11 (9 before).
- Merge danger: two-way door, only the game.

### 2027-01-01: Every weapon keeps its own slot
- Done: the bar and the bag listed the weapon in use first, so only two slots ever lit up and guns moved around while he swapped (found by Alvaro). Each weapon now stays in its slot until it is dropped, and Q goes through the slots from left to right.
- Evidence: a test goes around four weapons twice, drops one, and tries again with the same gear. It failed before the fix.
- Merge danger: two-way door, only the bag and the weapon bar.
### 2027-01-01: Points, the slot machine and the Hydro ray
- Done: the hits of a combo fill a pot (10, 20, 30 up to 50 a hit). A finisher doubles it, a dropped combo pays half, and getting hit loses it. One room in every block has a slot machine: 500 points a spin, three of a kind wins. Its rarest prize is the Hydro ray, which shoots rings of water. `tools/draw_slots.py` draws all of it.
- Decided by Alvaro: the combo pot, the slot machine and its prizes as in the mock-up, 2 in 100 for the ray, and shots that look like rings. Claude's choices, easy to change: the price, the other chances, 10 shots, one machine per block, pants or the points back when he already has the jacket, nothing for Dante, and another try at the Chief starts with the points he had at that wave.
- For testing: L starts a new run at a slot machine with 5,000 points. Take `test_slots` out before a release.
- Evidence: tests for the pot, every prize in every room, the real chances over 40,000 rolls, and the ray at every angle, both ways. In 48 simulated runs of four waves each, with up to three spins after every wave: random pressing won 0 (0 without the machine), S S D 19 (19), combos with specials 36 (35). Good play earned about 7 times the points of random pressing.
- Merge danger: two-way door, only the game.

### 2027-01-01: Level 1 with its story
- Done: start screen, pause menu (Esc or Start, and by itself when the window loses focus or the gamepad disconnects), an intro, a level of four waves, the Chief's entrance, and combos that are learned: one special with its finisher after each wave, and a weapon's combos with the weapon.
- Decided by Alvaro: the order, story unlocks, one special per wave, the amateur boxer, the Chief after wave 4, and the lines of the scene. Claude's choices, easy to change: the Chief once saved him from a burning ring, the fire engine, the order shove, spinning sweep, flying kick, uppercut, and losing to the Chief restarts at wave 4 without the scene.
- Name: Alvaro picked "Dumpster Fire". Not checked yet: whether someone else already uses it.
- Evidence: tests for both scenes (untouched, mashed and skipped), every lesson both ways, the pause and the next try. In 12 simulated runs, random pressing reached the Chief once and never won, and a player who used what he learned reached him 9 times.
- Merge danger: two-way door, only the game. The twelve waves are kept as `Level.long_night()`.

### 2026-12-28: He can leave a room from the wall
- Done: walking left until the wall stopped him put him 1 px out of the exit's reach, so holding up did nothing (found by Alvaro after the pizza trade, but it was true in every room). The whole left end now counts.
- Evidence: every room's test now walks to the wall before leaving.
- Merge danger: two-way door, only the rooms.

### 2026-12-28: The pizza trader and both sword scenes
- Done: one room in a hundred has the trader. E trades every weapon and all armor for a slice, and one of two scenes gives him Sparda's Sword: the slice as the amulet, or the delivery with a false end screen that breaks. The sword is in the move list (only while he has it), the bag and the weapon bar.
- Decided by Alvaro: the trade, the 1% chance, both scenes at 50/50, and the false end screen. Claude's choices, easy to change: the scene heals him fully, he can trade with empty hands, and the trader never comes with an ambush.
- For testing: P starts a new run at the trader, and pressing it again brings the other scene. Take `test_trader` out before a release.
- Evidence: tests play both scenes while mashing every button, and check the false end can't restart the run.
- Merge danger: two-way door, only the game.

### 2026-12-28: Sparda's Sword (fighting part)
- Done: Dante's look, the sword on his back, and combos that change its form: S S S sword, D D D scythe, S D S whip, with three finishers (Greatsword slam, Spinning scythe, Devil's leash). `tools/draw_dante.py` and `tools/draw_sparda.py` draw it all.
- Decided by Alvaro: the whip as third form, strong but heavy, one combo per form, and that it may be a bit too strong because it is rare.
- Evidence: tests for each combo, finisher and rule, both ways. Each hit of a combo freezes longer and shakes more than the one before, and a sword hit stops everyone for that moment. In 12 simulated runs up to the end of the Chief, with the sword from the start, random pressing and S S S won none, mixed combos won 10 to 12, and S S D without the sword won 6.
- Merge danger: two-way door, only the game.

### 2026-12-28: The Chief redrawn, with a third phase
- Done: new limbs and movement for the Chief, with his axe blade facing forward. With 28% of his health left he tears a fire hose off a hydrant near the end of the street, which puts out his fire, and fights with it: a low lash, a high lash, and a throw that pulls the hero into a punch. His health went from 440 to 500.
- Decided by Alvaro: the look of the first Chief, the hose from the background, and lashes plus a grab. Approved on video.
- Evidence: tests for each hose attack, how to answer it and breaking free, both ways. In 12 simulated fights each, players who never parried won none, 60% parries won 9, and perfect parries won 12 within a minute.
- Merge danger: two-way door, only the game.

### 2026-12-28: Another try starts at wave 10
- Done: after losing to the Chief, any button brings the hero back to wave 10 with full health and the gear he had there. Losing on the way back to the Chief starts at wave 10 too. Holding restart still goes back to the start of the street.
- Decided by Alvaro: wave 10, instead of right at the Chief or the start of the street.
- Evidence: tests for weapons, bullets, armor, supplies and the closed street over two tries, and a run on the real screen.
- Merge danger: two-way door, only the game.

### 2026-12-28: The Chief, a boss after wave 12
- Done: the hero's old fire chief with a chop, a low swing and a charge, a stun after each parry, a second half on fire, his own health bar, and a special kill where the hero takes his axe and holds up his helmet.
- Decided by Alvaro: the Chief himself, one-hit kills only hurt him while he is stunned, and a special kill made for him.
- Evidence: tests for every attack, dodge, parry and the ending, both ways. In 12 simulated fights each, random pressing, S S D and kicks alone won none, combos with finishers won 12 with little health left, and perfect parries won 12 within a minute.
- Merge danger: two-way door, only the game.

### 2026-12-27: Drop kicks always kill
- Done: the drop kick and the flying kick kill the nearest zombie, the Rocket kick kills everyone in front, and zombies never shrug them off. He still falls after each.
- Decided by Alvaro: "drop kick should still one shot since you get punished by using it". The Rocket kick killing the whole line is Claude's choice.
- Evidence: tested on both zombie types, both ways, after repeats and in long combos. In 12 simulated 12-wave runs each, only kicking and random pressing won 0.
- Merge danger: two-way door, only the game.

### 2026-12-27: Rooms and nine more waves
- Done: seven rooms behind open doors (three per block, picked by a seed), searching furniture, ambushes, a street of four blocks and 12 waves with up to 3 Spitters at once. The diner became a market.
- Evidence: 1,531 checks. A fresh review found 9 problems, all fixed. Of 12 simulated 12-wave runs, random pressing won none (fell in wave 2 to 4), combos with specials won 2, finishers with shots won 8.
- Merge danger: two-way door, only this game.
- Notes: rooms never hold bandages; with them, random pressing won 5 to 8 of 24 short runs.

### 2026-12-27: Glowing zombies and special kills
- Done: a real combo makes a weak zombie glow, and E up close plays one of five special kills that earn a bandage. Bandages no longer lie on the street.
- Evidence: every kill is tested on both zombie types, both ways. In 24 simulated runs each, random pressing won 1 to 5 (about half before), S S D 23, combos with specials 23.
- Merge danger: two-way door, only the game.
- Notes: E only works between moves. When it could interrupt his attack, random pressing with a gun won 9 of 24.

### 2026-12-27: The bag and carried weapons
- Done: one big and two small weapons, all visible on him, swapping with Q, the bag screen (I), jacket, pants, bandages and bullets kept in the bag, bandaging that takes a second.
- Evidence: tests for carrying, swapping, supplies, armor and the bag screen. In 12 simulated runs each, random pressing won about 6, finishers mixed with shots won 12.
- Merge danger: two-way door, only the game.

### 2026-12-27: Guns and the secret bazooka
- Done: handgun, rifle, bullet boxes, aiming with F, empty guns as clubs, one weapon at a time, and the bazooka behind a secret code. New move list page.
- Evidence: tests for every gun, both ways. In 12 simulated runs each, random pressing with guns won 3, only shooting won 0, finishers mixed with shots won 11. A fresh review found 10 problems, all fixed.
- Merge danger: two-way door, only the game.

### 2026-12-27: Parry in every direction, restart button
- Done: the parry works from both sides at once and in the air, has no cooldown after a success, and a miss looks calmer. Restart button (click, or hold R / Start).
- Evidence: tests for each, both ways. A fresh review found 4 problems, all fixed.
- Merge danger: two-way door, only the game.

### 2026-12-27: Parry and Spitter
- Done: a tap on A (LB) within 10 ticks before a hit parries lunges, grabs and acid. The zombie is stunned long enough for a full combo, and acid flies back. A miss leaves him open for 24 ticks and takes the parry away for one second, shown by a bar over his head. The Spitter keeps its distance and spits acid that can be jumped or parried. One is in wave 2, two in wave 3.
- Decided by Alvaro: both, from three options each, the cooldown, that acid can be parried, and a yes to the video.
- Evidence: `tools/test.sh` presses parry on every tick around each attack, both ways. In 12 simulated runs each, random pressing won 0 to 2, only parrying won 0, and a simple player won 9. A fresh review found 5 problems, all fixed.
- Merge danger: two-way door.
### 2026-12-27: Zombies get used to loose hits, and the axe breaks
- Done: after 6 loose hits (neither a special nor the third move of a chain) zombies shrug off everything but those two, and they forget one every 2.5 seconds. An axe breaks after 10 swings that hit, and marks under the health bar show what is left.
- Decided by Alvaro: both rules, each picked from three options.
- Evidence: `tools/test.sh`. In 12 simulated runs each, pressing buttons at random won 0 without the axe and 3 with it, where it used to win all 12. A slow, simple player won 10 and a strong one 12. With a limit of 5 and no forgetting, random pressing won 0, but the simple player only 5.
- A fresh review found 5 problems, all fixed. Zombies now also remember a repeated move for 7 seconds instead of 5, which ends the last known way to win with one kick.
- Merge danger: two-way door.
### 2026-12-27: Drop kick and flying kick swap how they move
- Done: the drop kick (from a jump) flies far forward, and the flying kick is a short hop that bounces off the zombie. Both leave the hero down, hit or miss, and so does the Rocket kick, which still goes through everyone in front.
- Decided by Alvaro: the swap, and that both kicks end with a fall.
- Evidence: `tools/test.sh`. In simulated runs, repeating either kick, or mixing the two, never won. Combos that end in a kick now win much less often, because the fall leaves him open; combos with the other finishers are about as strong as before.
- Merge danger: two-way door.
### 2026-12-27: Move list screens and input display
- Done: the text move list is now three screens with key icons and the hero playing each move. Tab opens them, and the fight waits meanwhile. The player's own inputs run along the top of the screen, like Street Fighter's training mode. Icons change to gamepad buttons when a gamepad is used.
- Decided by Alvaro: pictures instead of text, after seeing them, and the input display.
- Evidence: `tools/test.sh` plays every entry of the move list exactly as shown, both ways. A fresh review found 7 problems, all fixed.
- Merge danger: two-way door, screens only.
### 2026-12-27: Axe finishers and the axe on his back
- Done: Rising axe, Axe whirlwind (he lets go of the axe at the end) and Falling chop (cuts a zombie in half). The axe has a black outline, hangs from a strap on his back, and is drawn and put away with animations. Both whirlwinds now hit behind him only once he has turned around. `tools/draw_axe_art.py` draws the axe sheets.
- Decided by Alvaro: all of it, after three videos and two rounds of corrections.
- Evidence: `tools/test.sh`. Drawing the axe adds no delay to a swing. In simulated runs, repeating any single attack never won, the falling chop included, also for a player who waits until zombies stop shrugging it off. A fresh review found 5 problems, all fixed.
- Merge danger: two-way door.
### 2026-12-27: Finishers
- Done: a special after a chain of two or more landed moves becomes a finisher: Battering ram, Rocket kick, Whirlwind or Sky breaker. It does 2x damage after two moves, 2.5x after three, 3x after four. Plain hits do about 20% less.
- Decided by Alvaro: this reward, that one chain can end in different finishers, and these four, after seeing them in a video.
- Evidence: `tools/test.sh` plays three chains into all four endings, both ways, with and without the axe. In simulated runs, repeating any single attack never won, and random button mashing won 3 of 6 without the axe.
- Merge danger: two-way door.
### 2026-12-27: Forgiving specials, smooth motion, no winning by mashing
- Done: quarter circles may skip the diagonal and go slower. Movement is drawn between ticks, so it is even on 75, 120 and 144 Hz screens. Zombies shrug off a command used too often (the 4th normal in a row, or a special or drop kick used in 2 of the last 4 hits): no damage, and the zombie grabs back.
- Decided by Alvaro: the shrug-off rule, picked from three options, and that mashing any one button must not win. Alvaro wants three options with upsides and downsides for every gameplay decision.
- Evidence: `tools/test.sh`. In simulated runs of the street, repeating any single attack never won, with or without the axe. S S D won 5 of 6 and longer mixes 6 of 6. Pressing all buttons at random still wins. A fresh review found 7 problems, among them a way to win by mashing D with the axe; 6 are fixed. Left as is: a player who waits 5 seconds between bursts of one special can still win.
- Merge danger: two-way door.
### 2026-12-27: Godot 4.8
- Done: moved from Godot 4.7 to 4.8, the newest stable version, because Alvaro asked for the latest. The first playable version (PR 15) is merged.
- Evidence: `tools/test.sh` on 4.8, a browser build, and 78 simulated runs of the street that end exactly the same on 4.7 and 4.8.
- Merge danger: two-way door. Everyone who opens the project needs Godot 4.8.
### 2026-12-27: Richer street background
- Done: the street now runs from the fire station past shops and a cinema to a burning building and a boarded-up hospital, with a far skyline and moving fire, smoke and steam. Alvaro found the first version plain and approved this one from a before and after picture.
- Evidence: `tools/test.sh`, a full recorded run, and the browser build.
- Merge danger: two-way door, looks only.
### 2026-12-27: Risky drop kick, stuck axe, axe on the back, new spinning sweep
- Done, all asked for by Alvaro on a call: the drop kick kills one zombie but leaves the hero down for about 1.2 seconds, and zombies hurry in. The fourth axe hit in a row sticks in the zombie, with blood, until the hero kicks it off. The axe is on the hero's back while running and jumping. The spinning sweep is redrawn as one slower full turn.
- Chosen by Claude: one kill per drop kick, the "fourth hit in a row" rule, and blood dripping from the axe as the warning.
- Evidence: `tools/test.sh`. In a simulation, a bot that only drop kicks lost 8 of 10 runs, and one that uses chains won all 10. A fresh review found 7 problems (no way to escape while the axe was stuck, lost kick presses, falling without kicking, kicks wasted on dead zombies, blows helping the hero up); all fixed, each with a check.
- Merge danger: two-way door, same as step 1.
### 2026-12-27: The full night street
- Done: a street four screens long with pools of light, three waves of 3, 5 and 7 zombies that lock the screen, two axes, two bandages, a win screen and a retry screen. It replaces the practice street.
- Evidence: `tools/test.sh` plays the street from start to end, and loses it too. A fresh review found 8 problems (an axe just out of reach, a camera jump on knockout, zombies gliding in, Start not restarting, missing gamepad help); all fixed.
- Merge danger: two-way door, same as step 1.
### 2026-12-27: Fireman axe and new zombie animations
- Done: the axe is picked up from the street, chops, swings, slams (both buttons) and can be thrown for one instant kill. Zombies have ten new animations: sway, limp, lunge and grab wind-ups, bite, two hit reactions, tumble, get up, and a second death.
- Evidence: `tools/test.sh`. A fresh review of the axe found 6 problems, all fixed with checks.
- Merge danger: two-way door, same as step 1.
- Notes: Alvaro asked for more zombie animations. The drawings are in `assets/zombie/zombie_moves.png`, one row each, so a row can be redrawn without touching code.
### 2026-12-27: Zombies that fight back
- Done: zombies walk up, lunge, grab, take turns (two attack at most), and die. The hero can be hurt, mash free of a grab, and be knocked out. The practice street sends groups of 1 to 4.
- Brought forward from step 4: a simple health bar, because fights can't be judged without it.
- Evidence: `tools/test.sh`, including dodging, interrupting, crowds and long random fights. A fresh review found 5 problems (a throw in the wrong direction, lost mash presses, look-alike attacks, two weak tests); all fixed.
- Merge danger: two-way door, same as step 1.
- Decision (Alvaro): keep the original axe, bat and gun aiming drawings, not the straightened copies.
### 2026-12-27: Movement and combat core
- Done: rebuilt the hero as a tick-based fighter with motions, chains, cancels, buffering and hitstop. Added a practice street and a browser build. Removed the old player, zombie, inventory and level code (still in git history).
- Added beyond the scope page: jab, cross and uppercut from the new hero drawings Alvaro liked, so S now starts with a jab and the uppercut can launch.
- Merge danger: two-way door. It replaces all game code, but the old version stays in git history.
- Evidence: `tools/test.sh` plays every move, chain and special facing both ways. A fresh review found 7 problems (blocked presses, wrong facing, walking through zombies, extra air jump, repeated bowling hits, a test gap, chains on a miss); all fixed, each with a check.
- Notes: the struggle and item art is kept for steps 2 and 3.
