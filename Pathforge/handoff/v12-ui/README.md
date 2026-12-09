# Pathforge v12 — UI and AI handoff

**These PNGs are source-based UI reconstructions, not Roblox Studio screenshots.** They were captured from a browser representation of the actual current client constructors with explicitly synthetic demonstration data. Fonts, lighting, portrait framing, text metrics and some engine layout behavior are approximate. The 3D world, avatar, live paths, placement ghosts, particles and Roblox CoreGui are omitted. Each image carries this disclosure.

The native tower portraits use the shipped model catalogue. They do not use the uploaded character meshes. The original character models and the adapted motion system remain the game implementation.

## Start here

1. Give the next AI **NEXT-AI-PROMPT.txt**, **IMPORTANT-INFORMATION.md** and the images relevant to its task.
2. Use **screenshots/** for the 31 individual screen/state PNGs and a lobby coordinate diagram. The initial loadout/Mutation/Recruitment captures are the most useful for UI work.
3. **viewer.html** lets you switch among the same exported screens locally. It needs the adjacent data.js, vendor, fonts and icons folders. PNGs remain the easiest files to share. If local HTML is restricted, run `python3 -m http.server 3000` from this folder and open `http://localhost:3000/viewer.html`.
4. **playable/Pathforge-Lobby-v12-Studio.zip** is the actual latest playable game. Extract and open its .rbxlx in Roblox Studio, then Play. This is separate from the browser viewer.
5. **editable-project/** contains all 78 current runtime scripts, actual definitions, tests, asset data and the place builder. It excludes large FBX originals and historical Blender scenes. For the complete history/assets use the repository below.

## Exact source revision

Game code: `3a54ee9bea06430ff51714f6dfe049cfb1ef7f79`. Repository: https://github.com/yolozanarchy-spec/cool-rpg-/tree/pathforge-prototype/Pathforge

The earlier `handoff/Pathforge-AI-Handoff.zip` is an archived v3 handoff. Use this v12 bundle for the current project. The supplied fantasy artwork in the conversation was visual direction, not evidence of a rendered implementation; these exports follow the actual v12 source instead.

## Screen index

| File | Screen/state |
|---|---|
| [01-lobby-overview.png](screenshots/01-lobby-overview.png) | Lobby overview |
| [02-loadout-hall.png](screenshots/02-loadout-hall.png) | Loadout Hall |
| [03-equip-unit.png](screenshots/03-equip-unit.png) | Equip unit / six slots |
| [04-duplicate-units.png](screenshots/04-duplicate-units.png) | Duplicate units |
| [05-king-inspection.png](screenshots/05-king-inspection.png) | King inspection |
| [06-mutation-shrine.png](screenshots/06-mutation-shrine.png) | Mutation Shrine |
| [07-recruitment.png](screenshots/07-recruitment.png) | Recruitment Workshop |
| [08-catalogue.png](screenshots/08-catalogue.png) | Tower catalogue / first rows |
| [09-catalogue-planned.png](screenshots/09-catalogue-planned.png) | Tower catalogue / later rows |
| [10-help.png](screenshots/10-help.png) | How to play |
| [11-battle-menu.png](screenshots/11-battle-menu.png) | Battle Portal menu |
| [12-siege-settings.png](screenshots/12-siege-settings.png) | Siege host settings |
| [13-siege-ready.png](screenshots/13-siege-ready.png) | Siege queue / readiness |
| [14-attacker.png](screenshots/14-attacker.png) | Red attacker commander |
| [15-combat-preparation.png](screenshots/15-combat-preparation.png) | Defender HUD / preparation |
| [16-battlefield-plan.png](screenshots/16-battlefield-plan.png) | Build Mode / battlefield plan |
| [17-build-radial.png](screenshots/17-build-radial.png) | Build radial and supplies |
| [18-combat-overlap.png](screenshots/18-combat-overlap.png) | Combat / overlapping waves |
| [19-tower-inspection.png](screenshots/19-tower-inspection.png) | Placed-tower inspection |
| [20-milestone.png](screenshots/20-milestone.png) | Milestone upgrade choices |
| [21-wall-inspection.png](screenshots/21-wall-inspection.png) | Wall inspection |
| [22-supply-inspection.png](screenshots/22-supply-inspection.png) | Teleporter inspection |
| [23-victory.png](screenshots/23-victory.png) | Victory result |
| [24-defeat.png](screenshots/24-defeat.png) | Defeat result |
| [25-blacksmith.png](screenshots/25-blacksmith.png) | Blacksmith station mini-game |
| [26-mining.png](screenshots/26-mining.png) | Mining station mini-game |
| [27-corecharging.png](screenshots/27-corecharging.png) | CoreCharging station mini-game |
| [28-core-input.png](screenshots/28-core-input.png) | Core Charging / repeat sequence |
| [29-field-help.png](screenshots/29-field-help.png) | Field controls |
| [30-navigation-inspector.png](screenshots/30-navigation-inspector.png) | Navigation debug inspector |
| [31-interaction-prompt.png](screenshots/31-interaction-prompt.png) | Context interaction hint |
| [32-lobby-layout.png](screenshots/32-lobby-layout.png) | Source coordinate diagram of stations, pads and spawn |

UI tree data is in ui-snapshots.json; provenance is in SOURCE-MANIFEST.json. This is a handoff artifact, not a new game release. No gameplay source was changed to make the captures.
