# Pathforge — visual and gameplay polish v4

Build a maze, command five tower types, and walk the battlefield to support the defense. This update continues the existing Roblox prototype with a brighter medieval battlefield, connecting castle walls, native model improvements, milestone abilities and faster wave controls.

## Download and open

**[Get the Roblox Studio ZIP on GitHub](https://github.com/yolozanarchy-spec/cool-rpg-/blob/pathforge-prototype/Pathforge/dist/Pathforge-Polish-v4-Studio.zip)** → click **Download raw file** (the downward arrow) or **View raw**. The ZIP contains the game at its root; no code needs to be pasted.

1. Extract the ZIP.
2. Open **Roblox Studio → File → Open from File** and select **Pathforge-Polish-v4.rbxlx**.
3. The place opens with the existing model gallery. Press **Play (F5)**, not Run, to start the playable game and character.
4. Start with $2,000, 100 core health and a configurable allowance of 25 free wall segments. No wave starts automatically. The initial entry/core/boundary layout is valid.
5. Walk with standard Roblox controls or switch to commander mode to plan. Place towers, then use **Start Wave**. The toolbar above the hotbar has **Auto**, **Speed 1×–5×**, **Art Low/Medium/High**, and **Sound**. Select a leveled tower to choose milestone abilities. Construction also works during combat.

The [complete source ZIP](https://github.com/yolozanarchy-spec/cool-rpg-/blob/pathforge-prototype/Pathforge/Pathforge-prototype.zip) includes Luau source, Rojo configuration, tests, builders and documentation. Full-project users open `dist/Pathforge-Polish-v4.rbxlx`. Older v2/v3 place files remain in `dist/` for reference. An exact pre-update backup was preserved as `Pathforge-before-polish-v4.zip` in the task's shared downloads.

**Verification boundary:** 38 actual Luau sources compile, 44 named behavior tests pass, and catalogue/place/package checks run on Linux. Roblox Studio, live character movement, camera collision, real gamepad input, UI viewport tests, procedural animations, sound and live replication are unavailable here and remain **unrun**. See [testing evidence and Studio checklist](docs/TESTING.md) and `docs/validation.txt`; code compilation is not a Studio playtest.

## PC and controller controls

| Action | Keyboard / mouse | Gamepad |
|---|---|---|
| Move avatar / pan commander | WASD | Left stick |
| Normal character camera | Roblox mouse controls | Right stick |
| Switch character / commander | Tab | Y |
| Sprint in character mode | Hold Shift | Hold left-stick press |
| Select / place | Left click | RT, using center reticle |
| Rotate placement | R | RB |
| Build radial menu | Q | LB |
| Choose in radial | Mouse/button, 1–6 or directional input | Left stick / D-pad, then A |
| Quick build | 1–5 towers, 6 wall | Radial menu |
| Cancel / deselect | Escape or right click | B |
| Nearby interaction prompt | E | X |
| Manual repair selected nearby tower | Hold T | Hold LT |
| Rally nearby towers | F or HUD button | D-pad up when UI focus is clear, or HUD button |
| Commander zoom | Mouse wheel | D-pad down toggles near/far zoom |
| Commander orbit | Z/C; Shift + middle drag | Right stick |
| Commander drag pan | Middle drag | Left stick |
| Confirm mini-game / timing strike | E or Space | A or X |
| Mini-game nodes 1 / 2 / 3 / 4 | Number keys 1 / 2 / 3 / 4 | D-pad up / right / down / left |
| Toggle HUD focus | Click a button | View / Select button |
| Debug panel | F3 or debug button | Selectable debug button |

Menus use selectable buttons and Roblox GUI focus for controller navigation. These bindings are implemented but still require Studio controller-emulator and real-device testing. Touch/gamepad accessibility and rebinding are not considered verified.

Character mode uses the normal Roblox camera and movement. Nearby cursor/reticle placement is distance-limited. Commander mode preserves the avatar's location and the strategy view, disables avatar movement, and permits long-distance planning over the same validated grid. Neither mode changes match progression.

## Visual changes

- Bright meadow variation, rocky/tree borders, fortified boundary, glowing entrance, core shrine, utility village and moving route markers. Decoration stays separate from navigation. The full grid appears only while constructing or relocating.
- Improved silhouettes for all five towers, three actual village buildings and lightweight cosmetic movement, attack, crystal, gear and repair-arm animation. The native catalogue contains **17 reusable templates / 384 visible parts**, before repeated instances and procedural scenery/walls/evolution.
- Automatically connecting castle wall ends, straights, corners, T-junctions, intersections and mounted platforms. Footprints, immunity and routing rules remain simulation data.
- Brawler model evolution at levels **5 / 10 / 15 / 20**, plus armor/damage investment details. Other towers retain their base silhouettes for now.
- Gold/navy fantasy HUD, native 3D tower portraits, radial selector, pooled minimap, wave preview, selectable ability cards, contextual controls and match-result screens. Debug information is hidden by default.
- Bounded attack, critical, death, heal, repair, income, level-up and wave-clear feedback, with optional built-in audio and adjustable quality. Effects never apply authoritative damage or rewards.
- Existing character/commander modes, sprint, 25 reusable free walls, relocation, paid manual repair, Rally and three validated mini-games remain.

[Before/after model and battlefield renders](previews/README.md) use actual source geometry with Blender presentation lighting. **They are not Roblox Studio screenshots.**

## Milestone tower upgrades

At levels **10, 20, 30…**, each tower receives up to **three random compatible choices from a catalogue of 24 abilities**. Choose one from its inspection panel. The interval is configurable: the uploaded brief suggested five levels; this version follows your additional suggestion of ten. Brawler's visual evolution still happens every five levels.

Examples include Sniper chain lightning, **+0.1 damage per credited kill**, doubled upgraded range, splash, slow, an extra strike, lifesteal, anti-Tank damage, Banker interest, stronger/more sentinels and Engineer overclocking. Abilities are role-specific: a Banker receives economy/support choices rather than shooting abilities.

The server selects and validates offers, keeps them fixed until chosen, excludes owned abilities and queues choices if several milestones are crossed. Raw stat points stay independent. Kill growth belongs to that tower for this match, survives relocation and resets with the match. Mounted range remains exactly half upgraded ground range. Summons retain the configured hard cap of 12 per tower.

## Building and wave controls

Place towers/walls and spend upgrades during combat. The server rejects construction overlapping living enemies, walls across an enemy's current next waypoint, or walls disconnecting any active enemy or the spawn from the core. Rejection spends no money/free-wall allowance. Selling and relocation remain preparation actions.

**Auto-start is off by default.** The first wave always starts manually. When enabled, later waves begin after a 10-second real-time preparation countdown. Turning it off cancels the countdown; victory/defeat stops it and restarting resets it.

**Speed cycles through 1×, 2×, 3×, 4× and 5×.** Combat speed scales enemy movement, spawning, attacks, summons, income, repair rates and temporary combat-effect clocks together using fixed simulation substeps. Avatar movement, station mini-game timing/cooldowns, repair-input renewal and auto-start countdown stay in real time. Preparation runs at normal speed. Speed is defender-controlled and resets to 1× on restart.

## Defender stations

Stations sit in a utility area beside the main grid; they are not permanent path obstacles. Approach the physical station and use its interaction prompt during an active wave.

| Station | Activity | Starting reward / limit |
|---|---|---|
| Blacksmith | Five progressively tighter timing strikes | 5% tower damage per successful strike, up to 25% for 20 seconds; 60-second station cooldown |
| Mining | Activate the highlighted node before it expires; wrong/late inputs lose score | Up to $100; 60-second station cooldown |
| Core Charging | Watch and repeat increasingly long node sequences | Up to 15 temporary core shield HP, expiring after 30 seconds; 90-second station cooldown |

The server creates the session, validates each input and decides the reward. A score, timestamp or completion assertion supplied by a client is not authoritative. Only one station activity may be active at once. A normal wave clear now settles only already validated partial progress, helping short waves at high speed. Leaving range, cancellation, timeout and defeat still grant nothing. Station timing and cooldowns use real seconds; temporary combat rewards use game seconds. Cooldowns are match data and do not reset by changing cameras or respawning. Preparation practice can be enabled by a developer setting and pays nothing.

## Preserved strategy mechanics

The map remains 40×40 four-stud cells (160×160 studs), with customizable entry/core and one blocked boundary before wave one. Ground towers can be attacked and destroyed; ordinary walls cannot be damaged by normal monsters. All five starting tower types can be wall-mounted where placed on a wall, with exactly 50% of upgraded ground range. Removing a support drops its tower without deleting progression.

Navigation compares a peaceful route with a shortest physical corridor through vulnerable towers, adding estimated destruction time to the latter. It uses the configurable `peaceTime <= 0.5 × combatTime` decision and cached reverse fields rather than one full search per enemy/frame. That combat candidate is not a globally optimized combined travel-and-fighting path; see [handoff](docs/HANDOFF.md).

## Known limits

- **Studio integration remains unrun.** Test the complete checklist before publishing or describing the game as production-ready. Controller menu focus, camera/default-control conflicts, avatar networking and physical prompt behavior need actual engine testing.
- One active defender per server with spectators. Co-op, attacker mini-games/energy/siege, ranked play and persistence are not implemented. The mini-game session service is intended for reuse by future roles, not a completed attacker mode.
- Temporary effects and mini-game timing are server validated, but this does not make a local reflex/memory activity impossible to automate. No arbitrary client score or reward amount is trusted.
- Friendly sentinels do not block routes and still use simplified steering. The Knockback stat applies stagger/slow rather than physical displacement; milestone abilities use the current 24-entry server catalogue.
- Native models are anchored part rigs with procedural cosmetic posing, not skeletal animation. Only Brawler has level-based model evolution. Audio currently uses one built-in cue with variations. More parts increase real rendering/replication cost; CLI timings exclude those costs.
- Station pacing, latency tolerance, complete campaign balance, mobile/touch accessibility and actual low-end performance still need playtesting. Synthetic benchmarks compare 1×/5× over the same 20 game seconds; they do not establish live 5× FPS.
- Balance, complete campaign play, real-device accessibility and all target viewport sizes are unverified. No persistent base/account progression is included.

## Development and handoff

No paid assets, external asset permissions, HTTP access or DataStore settings are required. [Model previews](previews/README.md) distinguish actual native geometry from the earlier concept sheet.

```sh
python3 -m pip install -r tools/requirements.txt
python3 tools/verify.py --luau-bin /path/to/official/luau/tools
python3 tools/package.py --output-dir /your/download/folder
```

The verifier compiles actual sources, runs original/interactive/mini-game/polish suites and geometry checks, compares synthetic 1×/5× workloads, and rebuilds/reads the place. It cannot replace Roblox Studio integration checks. See [configuration](docs/CONFIGURATION.md), [testing](docs/TESTING.md), and [developer handoff](docs/HANDOFF.md) before extending the project.

The old `handoff/Pathforge-AI-Handoff.zip` is an archived **v3** snapshot. Use this README and `docs/HANDOFF.md` for v4.
