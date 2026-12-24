# Dev notes for Jack Bros Fantasy

Read all of this before changing the game. Players don't need this folder; it only holds notes and test tools.

## How the game is built
- The whole game is `../index.html`: one file, Three.js r128 from cdnjs, one big strict-mode script. No build step. Edit it directly.
- Many lines are long: a `//` comment in the middle of one switches off the rest of it, and `node --check` does not notice. Use `/* */` there.
- Edit with small exact replacements and check that each old text was found exactly once. The file is about 1 MB, so search it, don't read it top to bottom.
- Saves live in `localStorage`: `fantasyGamesProto_v1` (progress) and `fantasyGamesGfx_v1` (graphics). **Never rename them, never wipe them.** Old saves must keep loading: give every new save field a default.
- `?debug` in the address exposes `window.__dbg` for the tests. Add new things there if a test needs them.
- The same file is live in two places: this repository (`index.html`) and `Burdluver90/jack-bros-game-series` (`jack-bros-fantasy/index.html`), which is the website: https://burdluver90.github.io/jack-bros-game-series/jack-bros-fantasy/ . **In that second repository touch only `jack-bros-fantasy/index.html`.** The other folders are other games.

## Test tools (in this folder)
- `bash dev/setup.sh` once, then `bash dev/check.sh`. It must print `ALL CLEAN` before anything is pushed.
- `node dev/photos.js index.html 9871 h1,boss,xj1 /tmp/shots 1180 664` takes in-game photos (scene names are at the top of the file; add one for whatever is new). Look at the photos. A "GPU stall due to ReadPixels" message is harmless.
- `node dev/xrank-bot.js index.html <seeds> <weapons> <levels like 60r6> ` has a bot fight the X-Ranks: read the top of the file for the environment settings.
- `node dev/rescue.js index.html katana,frost 56r5 2` has a bot play the whole tannery mission. `node dev/crown.js index.html 5,20,28 /tmp/shots` takes photos of the crowning. `node dev/ultimates.js index.html` compares all ultimates.
- `dev/armory.js`, `dev/headquarters.js`, `dev/quickerrors.js` test the X-Rank gear, walking around headquarters, and each graphics level.
- Set `NODE_PATH=$(npm root -g)` for the node scripts. Run at most two at once, each on its own port.
- `bash dev/ship.sh "what changed" <path to a clone of jack-bros-game-series>` checks, then pushes to both.

## Choices that are already made (do not undo them)
**Story and tone.** Original characters, names and art only: inspired by hunter/leveling stories, never copied from one. Suitable for all ages: no gore, injuries stay off screen, no swearing, no romance.

**Ranks** go F, D, C, B, A, X. **There is no E rank.** The player looks like an F-Rank but is secretly the Ascendant. F-Ranks don't talk (same boat). D and C are rude ("waste of space"). Only B and above recognise the Ascendant. **After the crowning (`save.crowned`) everybody respects the player, F-Ranks included, and they do talk then.** Half of all A-Ranks are healers, on purpose: it sets up the Ant of Death battle.

**Classes.** The weapon decides the class: staff = Mage, spear and shield = Tank, dagger = Assassin, bow = Archer. Only mages wear hoods with a face you can just see; everyone else wears the Vanguard uniform with a hood. Colours: mages black and blue, assassins black and red, tanks green, archers silver.
- Tanks heal 3.5% of max health every 2 seconds. Assassins build a kill streak. Mage specials are held beams that drain mana.
- Moon Longbow and Phoenix Bow are magic bows: they scale with Magic Power and cost 10 mana a shot.
- Skills and ultimates grow with Magic Power, so they are weak for Strength or Perception builds. The Blood Greatsword is the first exception (it uses Strength too). Compare with `ultimates.js`.
- Weapon balance was tuned many times. New weapons should fit inside the existing range, and existing numbers should stay put unless a test shows a real problem.

**Levels.** 4 stat points and 10 max mana every level. A raid gives about 2 or 3 levels.

**Shadows (Gravecall).** After 6 regular kills the next one becomes a shadow; every other boss can be taken or rejected. Shadows are permanent until they fall in battle. Regular shadows are nearly helpless, boss shadows are beasts.

**Rifts** are places to explore: you travel, fight camps and stumble on the boss. No blessings to pick.

**X-Ranks.** Five real fights, each built around its class: Juno, Bram, Orrin, Kestrel, Vesper Kane. Vesper is the hardest: he holds back 1% per level below 75, and at 75 uses Overdrive. His Ricochet speeds up to 5 cuts a second (blue = deflect, red = dodge or deflect). **Every one of his attacks can be deflected**; `node dev/deflectall.js index.html` checks it. They scale with the player's level, weapon and trinket. All must stay a real challenge.

**Ant of Death** (level 80): outer shell, evasion mode, deflect timing. Vesper joins, loses, and five A-Rank healers save him.

**Ascendant Stars:** ten fall when an Ascendant dies, there are always fifty in the world (**each can be used exactly twice**, `useStar`; after that it goes dark and wakes up somewhere else), and the strongest things are made with them. Five Ascendants have died; Nell, the first, only stopped.

**X-Rank gear** comes only from the Armory: 5000 gold + 1 use of an Ascendant Star + 3 A-Rank items. X-Rank weapon missions are very hard on purpose.

**Codes** in the stats screen exist and must keep working, also after a rebirth. Don't list them in public text.

**Graphics.** Low up to Absolute Perfection (about 4x Ultra, with a warning). Shapes should be sharp and realistic, not blobs. Bow arms must never bend backwards or pass through the body. Touch controls must keep working.

**Headquarters** is a huge closed hall with about 200 Vanguards.

## Things that broke before
- Anything added to the scene by an attack must be removed when the fight ends in any way (`xGone`, `killEnemy`, `endRun`, `clearRun`). `leftovers.js` checks this; add new attacks to it.
- Attack beams must turn slower than the player can run.
- Check boss difficulty with a trinket on, not only without one (`GEAR=A`, `egg`, `mirror` or `rift` for `xrank-bot.js`).
- Anything a fight needs must also work when nothing is being drawn, or the bot tests give wrong numbers.
- A new constant used before it is defined crashes the whole game at load.
- **Speed budget:** Absolute Perfection was reported at 54 fps on an RTX 5060 (v69). That is the only real graphics card number there is. New things must not make it noticeably slower: compare triangles and draw calls in `photos.js` before and after.
- The tests themselves run on a computer without a graphics card, and nothing has been tested on a real phone. Say so honestly.

## Update log (newest first)
- v93: Speed training is easier again: lower goals (at most 2 times for fast players), lights stay longer, fewer and slower red walls, a hit slows you for less time.
- v92: The fewer shadows stand, the stronger each one is (`fewPower`: damage and health, `fewSpeed`: attack speed), for all of them and at any moment; it replaces `SOLO`. Gravecall has a third choice, only one (`gravecall('one')`), and sends home whoever does not belong to the choice, for free.
- v91: From Rift 50 on (once the Ant of Death is beaten) all monsters and bosses have 4.5 times the health, hit 20% harder, move 12% faster and pay 2.5 times the gold (`DEEP_K`). Raids, duels, trials and the tannery are not touched.
- v90: After the Ant of Death is beaten the Rift Map opens on Rift 50 and up (`deepOn`, `deepTop`, `save.deep`), because his shadow makes small Rifts too easy. The story Rifts (`save.rift`) keep their own page behind a button, so no story is skipped. Test: `node dev/deep.js index.html`.
- v89: What a shadow or a friend kills can never hurt the player any more (exploding bloats, fake monsters, Last Words): `hurtPlayer` and `envHurt` do nothing while `allyBlow` is set.
- v88 also: every boss you took answers Gravecall now (before: only one or two picked ones). `save.boss.home` lists the ones told to stay home; `pick` is no longer used.
- v88: Floor 2 of headquarters (`HL`, `hallMove`, `hallUp`, `hallUse`): two grand staircases you really walk up (`HL.at` 0 ground, 1 stairs, 2 upstairs; `P.pos.y` is the height), a bridge over the Great Doors, the Weapon Hall (take a weapon off its stand to equip it), the Hall of Shadows (choose which bosses come with Gravecall), your own room (nap, chest, journal) and a lounge. The stairs to the roof are upstairs now. What is upstairs is built the first time you go up and hidden while you are on the ground. Test: `node dev/floor2.js index.html [photo folder]`.
- v87: Gravecall asks first: everybody, or only the strong ones (`graveAsk`, `gravecall('all' | 'strong')`; bots with `__noStory` skip the question). The Ant of Death as a shadow is extremely strong on request (`ANT`, `antStep`): blinks to enemies, cuts everything around him 3 times a second, a storm of ten hits every 5.5 seconds, 80% damage to bosses, 25 times your health. All shadows are black with blue edges and eyes (`shadeMats`) and as big as they were alive. While only the strong ones stand, they get `SOLO` (2.5 times damage and health, faster attacks). Test: `node dev/shadows.js index.html`.
- v86: The roof of headquarters (`roofBuild`, `roofStep`, world `roof`; the mode is still `hq`): stairs beside the Great Doors, the city of Aurel at night, statues of beaten raid bosses and X-Ranks, a bell, fireworks, a campfire (`save.rested`: the next battle starts with the ultimate half full) and a telescope to find five golden owls (`save.roof.owls`). Test: `node dev/roof.js index.html [photo folder]`.
- v84: Magic markings (`markTex`, `magicBeam`): rune circles, a seal in front of the caster and symbols that wind around the beam, for the mana beam after Mana Control and for every mage beam in battle (effects High and up). Also `magicFloor`, `magicGate` and `magicHeld` for ultimates: all mages, Moon Longbow and Phoenix Bow.
- v83: Mana Control ends with a choice when the goal is reached: keep the rank, or risk it (`beastAsk`, `beastStart`, `beastStep`): fire the orb as a beam at a beast. Win: the rank and +3 Magic Power for good (`save.train.beast`, at most 20 beasts, each a little tougher; given again after a Rebirth). In requests, MP means Magic Power, not mana. Lose or leave: nothing from that session.
- v82: Speed training is a bit harder: the goal grows with battle speed (`speedGoal`, at most 3 times) and red walls come more often.
- v81: The training games happen in their own place, a castle courtyard (`yardBuild`, world `yard`, looks `yard` and `dusk`): walls, towers, torches, banners, hay-bale cover, launchers and six Vanguards who cheer. Archery uses the player's own bow (`myBow`: the one in hand, else the best one owned) and own arms (`bowArms`). First person looks around with the mouse even when the browser refuses pointer lock (`trainLook`). Speed training uses real battle speed and dodge length. Light effects on bright ground use `trPaint` (normal blending), not `trGlow`.
- v80: Code GOLD gives 200,000 gold, once per save.
- v79: The fill-in window of JBLVOBANTIDEV asks for the rank of every weapon, gold and stars, and can be opened again at any time to repair a save.
- v78: Code JBLVOBANTIDEV undoes JBLVOBDEV. The dev code keeps a copy of the save in `save.pre`; saves that used it before this version have no copy, so the player fills in what they had (`undoAsk`, `undoDev`). Test: `node dev/undodev.js index.html`.
- v77: Training games (mode `train`, `TRAIN`/`TN`, `save.train` = ranks 0-10 per game, kept after a Rebirth): Archery in first person (arrow damage, critical chance), Speed (attack speed, move speed, dodge), Endurance and Health (health, less damage taken), Mana Control (everything costs less mana, `manaSave()`). Any class can do any of them. Open them with the Training button or the training ground in headquarters. Test: `node dev/training.js index.html [photo folder]`. Every Assassin weapon heals for 10% of the damage it does (`ASSASSIN_STEAL`), on Lee's request.
- v76: Agility makes a dodge longer (`agiDodge`, 1% a point, at most twice as far). Moon Longbow buff on Lee's request: normal shots +9%, Falling Moon +30%, Lunar Annihilation about twice as strong and wider.
- v75: finished raids, the Ant of Death included, can be fought again from the Rift Map (1500 gold, 5000 for the final battle, no story progress). Double move speed from Agility.
- v73: Rift bosses rebuilt to about 75% of Vesper from Rift 10 on (`toughen`, measure with `dev/bosses.js`; the first Rifts climb towards it, guardians of earlier zones are about half as much tougher). Real fire (`fireSheet`, `bigFire`) instead of cones. Vesper shows his injuries: cracked armor, torn cape and a word next to his health bar in the duel; bandages and a slowly climbing bar with the healers in the Ant of Death battle (never blood). Agility gives +2% move speed a point (`agiMove`, separate from `agiSpeed`, which is only for dodging): no limit in a battle (`fightK`), at most +100% outside of one. Settings (G) has a General part with four difficulties (`DIFF`, `save.diff`); **all balance numbers are for Normal**. People far away in headquarters keep their real clothes and shape.
- v71: the deflect window is about twice as long for every fight (0.5 s + Agility and Perception, up to 1 s; the 0.5 was asked for), and a missed deflect is ready again sooner. Every deflected Ricochet cut slows him by 7% (`RICO_DRAG`) for the rest of that Ricochet.
- v70: Vesper does 15% less damage.
- v69: all of Vesper's attacks can be deflected, red Ricochet cuts included (a new color needs a new deflect).
- v68: Crimson Tempest charges at most 6% a second (`CRIMSON_CHARGE`, about 20 seconds between uses; it was ready a second after it ended when fighting a group). To make up for it, the greatsword's normal hits do 15% more and heal 2% of max health.
- v66: Crimson Tempest gives back 50% of the damage it does as health (`steal` in `strike`).
- v65: an Ascendant Star can be used twice.
- v64: saves that finished the old version of that mission get the crowning on their next visit to headquarters.
- v63: the D-Rank Rift that turns into an A-Rank is rebuilt ("The Rift That Lied"): two maps to explore, four recruits trapped in crystal, a much harder Red Warden. Winning it leads to the crowning cutscene (sixth X-Rank, gold cape and crown), and after that everybody in headquarters respects the player. Blood Greatsword buffed: Crimson Tempest is bigger, pulls enemies in, poisons them and ends with a slam.
- v62 (from playtesting): scenery between you and the camera steps aside, the black hole no longer whites out the screen, the Great Hammer has a glowing rim instead of a flat orange plate, event cards no longer cover the health bar.
- v61: the story of the Ascendant Stars (scene 'Fifty Stars', three lore pages); calmer look for the 75 slashes.
- v60: Vesper's Step does 75 slashes instead of 30.
- v59: three all-new X-Rank trinkets replaced the old three (their ideas were asked to go): Wyrm Egg (a dragon that grows), Mirror of Two Selves (copies of you), Pocket Rift (black hole). Old ones in a save turn into new ones. Vesper's Step is much stronger.
- v58: better X-Rank trinkets (Storm Idol thunderstorms, Crown Shards guard that stops a hit, Hourglass that slows time). X-Ranks now also scale with your trinket.
- v57: Vesper's Step does 30 slashes within 5 feet after a dodge.
- v56: fixed attacks staying behind after a fight; slower beam for Orrin.
- v55: all five X-Ranks are real class-based fights.
- v54: the Armory and nine pieces of X-Rank gear.
- v53: half of all A-Ranks are healers.
- v52: the Grand Hall headquarters.
- v50-51: Vesper Kane's real fight, Ricochet, and his part in the Ant of Death battle.
