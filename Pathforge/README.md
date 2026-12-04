# Pathforge — 3D model upgrade v0.2

Design the maze. Build the bastion. Let the enemy choose whether to go around your towers or fight through them.

This is a separate project from Cool RPG. It includes real Luau gameplay code, a generated Roblox XML place, and Rojo-compatible source. All visuals use native Roblox parts and UI; no paid assets, external plugins, API keys, or external runtime downloads are needed to play in Studio.

## Direct Studio download

[Download the Studio ZIP](https://github.com/yolozanarchy-spec/cool-rpg-/raw/refs/heads/pathforge-prototype/Pathforge/dist/Pathforge-3D-v2-Studio.zip) — extract it, then open `Pathforge-3D-v2.rbxlx` with **Roblox Studio → File → Open from File**. The ZIP prevents your browser from displaying the XML as a web page. A ready-made model showcase is visible immediately; press **Play** for the game.

## GitHub downloads

- [Download the complete project ZIP](https://github.com/yolozanarchy-spec/cool-rpg-/raw/refs/heads/pathforge-prototype/Pathforge/Pathforge-prototype.zip)
- [Download the Roblox place](https://github.com/yolozanarchy-spec/cool-rpg-/raw/refs/heads/pathforge-prototype/Pathforge/dist/Pathforge.rbxlx)

These files live on the dedicated `pathforge-prototype` branch under `Pathforge/`. The original Cool RPG project is preserved.

## 3D model previews

The game uses **3D Roblox parts with an angled strategy camera**. Version 2 implements 14 native model designs: five detailed towers, five character-shaped enemies, a sentinel, crenellated wall, faceted core and entry rune. See the [actual upgraded model render and import instructions](previews/README.md). The earlier concept art remains a separate aspirational reference.

## Open in Roblox Studio

1. Download and extract `Pathforge-prototype.zip`.
2. In **Roblox Studio**, use **File → Open from File…** and select `dist/Pathforge-3D-v2.rbxlx`.
3. The place opens with a visible 3D model gallery. Press **Play** (F5), not Run, to start the game. Wait for the HUD. The camera is controlled by a LocalScript and no avatar is spawned.
4. Start in preparation with **$2,000** and **100 core health**. No wave starts automatically.
5. Build walls and a mix of towers. The default entry, core and north boundary are valid, so marker setup is optional. Try two Snipers near the middle of the route plus a Brawler and a Banker, leaving a budget for walls. This is a starting experiment, not a verified winning build.
6. Click **Start Wave**. After the wave, rebuild, repair and spend each tower's earned upgrade points.

No HTTP access, DataStores or Studio API access settings are required. The easiest import is the place file. Do not merge this place over an existing published experience; test it as a new place.

**Validation status:** 16 executable Luau simulation tests pass; all 28 source scripts compile; the model catalogue and actual exported prefabs also pass geometry/pivot/color checks; the XML place is read back and its embedded scripts checked. Roblox Studio is unavailable in the development environment. Studio loading, interactive UI/camera, rendering and live networking have **not** been run here. See `docs/TESTING.md` for the precise boundary between automated evidence and Studio checks.

## Controls

| Input | Action |
|---|---|
| WASD | Pan the angled strategy camera |
| Mouse wheel | Zoom |
| Middle mouse drag | Pan |
| Left click | Select a structure or place the active tool |
| Drag left mouse with Wall selected | Lay connected wall cells at a rate-limited pace |
| 1–5 | Select Brawler, Sniper, Summoner, Banker, Engineer |
| 6 | Select wall |
| R | Rotate a placement by 90 degrees |
| Right click | Cancel placement |
| Escape | Cancel placement and deselect |

The left planning panel selects entry, core and blocked boundary; these lock on starting the first wave. The twelve orange pads are designated spawn options. The map is 160×160 studs, with 40×40 four-stud cells. North is the far edge in the initial camera view.

Green previews indicate predicted valid placement; red previews explain why the move is invalid. The server makes the final decision. Drag slowly enough to let the preview keep up; wall placement catches up one cardinal cell at a time. Place a tower on an existing wall to mount it. The tower panel identifies **ground/vulnerable** versus **protected/half range**; select a tower to see its effective attack/support radius.

## The playable systems

- Custom spawn/core and one blocked boundary, grid-snapped structures, overlap/cost/limit validation, rotation, selling, repair, cancel and drag-wall placement.
- Permanent-wall connectivity validation that prevents sealing the core. Ground towers are traversable by destruction and may fill a corridor.
- Two cached reverse-Dijkstra fields per enemy profile, expected-route preview, route decision cooldowns, tower destruction and obstruction-change invalidation.
- Five towers: Brawler attacks nearby enemies; Sniper attacks at long range; Summoner raises allied sentinels; Banker generates wave-only income; Engineer repairs damaged towers.
- Exactly half range for wall-mounted towers, applied after upgrades; normal enemies cannot damage them. Selling or server-authorized destruction of a supporting wall drops the existing tower to ground. An internal siege API exists; there is no client siege button or multiplayer attack mode.
- Per-instance XP, increasing level thresholds, upgrade points, configurable stat caps, targeting choices and health/XP bars. Combat, summon damage, meaningful repairs and income each reward the correct owner tower.
- Walkers, Runners, Tanks, Berserkers and Healers; Berserkers also engage adjacent exposed towers, Healers restore nearby enemies, and enemies retaliate against summoned units.
- Twenty manual-start mixed waves, a 6×-health Tank on wave 20, cash rewards, kills, remaining counts, upcoming composition, victory, defeat and restart.
- Server-owned money, building ownership, damage, upgrades and progression. The first player defends; other connected players spectate. The next spectator inherits the base if the defender leaves.
- Navigation inspector, local path/range overlays, pooled local attack traces, central simulation loop and spatial buckets for tower target queries.

## Prototype limitations

- **Not Studio playtested.** First verify the Studio checklist before publishing. No claim of a fully balanced or production-ready game.
- One match and one active defender per server, with spectators. Co-op, siege players, mini-games, ranked play and persistence are future work.
- All five towers are wall-mountable. For Summoner and Engineer, the same 50% range rule affects control/repair radius.
- Combat route planning uses the shortest geometric corridor through ground towers, then adds their estimated destruction time. It does not optimize the combined travel-and-fighting cost across every alternative corridor. Peaceful routes avoid all ground towers. See `docs/HANDOFF.md` for the exact 50% rule and a future routing improvement.
- Navigation uses cardinal movement. Tower HP changes invalidate fields when crossing 25% health buckets; structural changes invalidate immediately. Estimates ignore future healing, tower regeneration, allied-unit fights and incoming defender damage. Decision/target persistence avoids per-frame replanning.
- The `Knockback` upgrade currently applies a short stagger/slow; physical displacement is deferred. Cleave and penetration are working simplified multi-hit effects. Milestone counters are stored but milestone abilities are not implemented.
- Friendly sentinels phase through structures and cannot block paths. They are not fully routed agents. Healers use a configured fallback attack of 4 damage at 1 attack/sec.
- Structures can be modified only between waves. Nonfunctional button states are enforced by the server and explained by feedback. Keyboard bindings are configured in `Config.Controls`; HUD hints currently describe the default bindings.
- Desktop mouse/keyboard first. UI scales with viewport size but touch controls, gamepad and accessibility testing remain unverified.
- Enemy Models move on the server at 10Hz. The richer multi-part art increases rendering and replication work; live profiling remains required. Client interpolation and large-wave replication profiling are future work. Synthetic simulation timings exclude rendering/network cost.
- The map, all builds, match XP and money reset on restart. No save/load of layouts or persistent account progression.
- The linked visual references were treated as style direction. This is an original placeholder-part presentation, not a reproduction of the referenced screenshots.

## Source and rebuilding

`src/ReplicatedStorage/Shared` holds config and data. `src/ServerScriptService/Services` contains the authoritative game simulation and the Roblox world adapter. `src/StarterPlayer/StarterPlayerScripts` contains camera, building, HUD, local visuals and the client entrypoint.

Use `default.project.json` with Rojo if you already use it; Rojo is optional and wasn't executed here. Runtime-generated models, Remotes and GUI do not need to be manually created. For an asset-free place build:

```sh
python3 -m pip install -r tools/requirements.txt
python3 tools/build_place.py
```

With the official Luau CLI on your PATH:

```sh
luau tests/run.luau
luau tests/benchmark.luau
python3 tools/verify.py --luau-bin /path/to/luau/tools
```

The ZIP includes the source, documentation, builder, tests and place. See `docs/CONFIGURATION.md`, `docs/TESTING.md` and `docs/HANDOFF.md` before expanding the prototype.
