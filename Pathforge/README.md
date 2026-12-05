# Pathforge — interactive defense update v3

Build a maze, command five tower types, then walk the battlefield and support the defense during each wave. This continues the existing Pathforge prototype and retains its native 3D models, grid construction, enemy route decisions, 20 waves and independent tower upgrades.

## Download and open

**[Download the compact Roblox Studio ZIP](https://github.com/yolozanarchy-spec/cool-rpg-/raw/refs/heads/pathforge-prototype/Pathforge/dist/Pathforge-Interactive-v3-Studio.zip)**. This ZIP downloads as a file instead of showing XML in your browser.

1. Extract the ZIP.
2. Open **Roblox Studio → File → Open from File** and select **Pathforge-Interactive-v3.rbxlx**.
3. The place opens with the existing model gallery. Press **Play (F5)**, not Run, to start the playable game and character.
4. Start with $2,000, 100 core health and a configurable allowance of 25 free wall segments. No wave starts automatically. The initial entry/core/boundary layout is valid.
5. Walk with standard Roblox controls, or switch to commander mode to plan the maze. Place towers, then use **Start Wave**. During combat, manually repair nearby towers, use Rally or visit the three stations in the utility area.

The [complete source ZIP](https://github.com/yolozanarchy-spec/cool-rpg-/raw/refs/heads/pathforge-prototype/Pathforge/Pathforge-prototype.zip) includes Luau source, Rojo configuration, tests, builders and documentation. Full-project users open `dist/Pathforge-Interactive-v3.rbxlx`. Version-2 place files remain in `dist/` for reference. An exact pre-update backup was preserved as `Pathforge-before-interactive-v3.zip` in the task's shared downloads.

**Verification boundary:** executable source/geometry tests and build checks run on Linux. Roblox Studio, live character movement, camera collision, real gamepad input, UI viewport tests and live replication are unavailable here and remain **unrun**. See [testing evidence and Studio checklist](docs/TESTING.md) and `docs/validation.txt`; code compilation is not a Studio playtest.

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

## Changes in this update

- A standard playable character, sprinting, safe spawn/respawn handling, collision groups and a second interchangeable camera mode.
- Context-aware keyboard/gamepad actions, a radial build selector, a normal hotbar and selectable menus.
- Compact money/core/wave/remaining HUD; tower inspection only when selected; collapsible preparation and debug information; simple minimap and temporary-effect/cooldown information.
- Nearby structure/station prompts, continuous paid manual repair and Rally: 20% attack speed for 8 seconds in a 20-stud radius, with a 45-second cooldown at the starting settings.
- A reusable 25-wall allowance: removed free walls restore allowance and never yield gold. Additional segments cost the normal price. The maximum wall count and unsealed-route rule remain.
- Preparation-only tower relocation that preserves identity, progression, upgrades and current health rather than selling/rebuying the tower.
- Three server-session mini-games, with scoring, timings, range checks, cancellation, reward limits and match-owned cooldowns. Waves continue during activities.
- A reusable temporary-effect service, capped source replacement, expiration and core shields. End/restart cleanup is part of the match lifecycle.
- Additional tower feedback and health/progression information while preserving the existing five tower roles and per-instance stat upgrade system.

## Defender stations

Stations sit in a utility area beside the main grid; they are not permanent path obstacles. Approach the physical station and use its interaction prompt during an active wave.

| Station | Activity | Starting reward / limit |
|---|---|---|
| Blacksmith | Five progressively tighter timing strikes | 5% tower damage per successful strike, up to 25% for 20 seconds; 60-second station cooldown |
| Mining | Activate the highlighted node before it expires; wrong/late inputs lose score | Up to $100; 60-second station cooldown |
| Core Charging | Watch and repeat increasingly long node sequences | Up to 15 temporary core shield HP, expiring after 30 seconds; 90-second station cooldown |

The server creates the session, validates each input and decides the reward. A score, timestamp or completion assertion supplied by a client is not authoritative. Only one station activity may be active at once. Leaving range, cancellation or combat ending can terminate a session without a reward. Cooldowns are match data and do not reset by changing cameras or respawning. Preparation practice can be enabled by a developer setting and pays nothing.

## Preserved strategy mechanics

The map remains 40×40 four-stud cells (160×160 studs), with customizable entry/core and one blocked boundary before wave one. Ground towers can be attacked and destroyed; ordinary walls cannot be damaged by normal monsters. All five starting tower types can be wall-mounted where placed on a wall, with exactly 50% of upgraded ground range. Removing a support drops its tower without deleting progression.

Navigation compares a peaceful route with a shortest physical corridor through vulnerable towers, adding estimated destruction time to the latter. It uses the configurable `peaceTime <= 0.5 × combatTime` decision and cached reverse fields rather than one full search per enemy/frame. That combat candidate is not a globally optimized combined travel-and-fighting path; see [handoff](docs/HANDOFF.md).

## Known limits

- **Studio integration remains unrun.** Test the complete checklist before publishing or describing the game as production-ready. Controller menu focus, camera/default-control conflicts, avatar networking and physical prompt behavior need actual engine testing.
- One active defender per server with spectators. Co-op, attacker mini-games/energy/siege, ranked play and persistence are not implemented. The mini-game session service is intended for reuse by future roles, not a completed attacker mode.
- Temporary effects and mini-game timing are server validated, but this does not make a local reflex/memory activity impossible to automate. No arbitrary client score or reward amount is trusted.
- Friendly sentinels do not block routes and still use simplified steering. The Knockback stat applies stagger/slow rather than physical displacement; milestone counters exist but milestone abilities remain future work.
- Native models are static part rigs with simple cosmetic feedback, not fully skeletal animated characters. More parts increase real rendering/replication cost. Synthetic CLI timings exclude those costs.
- A station session is canceled without reward when its wave ends. Short early waves may finish before an activity can be completed; activity/wave pacing needs playtesting.
- Balance, complete campaign play, real-device accessibility and all target viewport sizes are unverified. No persistent base/account progression is included.

## Development and handoff

No paid assets, external asset permissions, HTTP access or DataStore settings are required. [Model previews](previews/README.md) distinguish actual native geometry from the earlier concept sheet.

```sh
python3 -m pip install -r tools/requirements.txt
python3 tools/verify.py --luau-bin /path/to/official/luau/tools
python3 tools/package.py --output-dir /your/download/folder
```

The verifier compiles the actual sources, runs original and interactive suites plus geometry checks, measures a synthetic workload and rebuilds/reads the place. It cannot replace Roblox Studio integration checks. See [configuration](docs/CONFIGURATION.md), [testing](docs/TESTING.md), and [developer handoff](docs/HANDOFF.md) before extending the project.
