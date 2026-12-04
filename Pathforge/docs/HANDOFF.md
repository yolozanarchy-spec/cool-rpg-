# Pathforge developer handoff

## Version 2: native model implementation

Actual native model geometry replaces the plain placeholders. `tools/create_models.py` writes a shared catalogue in `assets/models.json` and `Shared/ModelDefinitions.lua`; `ModelFactory` instantiates it, or clones prebuilt templates from `ServerStorage.PathforgeModels`. WorldService moves complete Models via PivotTo (including boss scaling), preserves the gameplay cell coordinates and remounts dropped towers. `tools/build_place.py` embeds a visible edit-mode showcase, a prebuilt 14-model library and a separate .rbxmx asset pack. The gallery is removed only in Play by WorldService. Rojo startup falls back to runtime model construction if prebuilt ServerStorage assets are absent.

The upgraded render is generated from the same geometry; the earlier AI concept art is not the implemented model set. Tests cover both the catalogue and exported geometry; Studio integration is still unrun. Static part rigs have no skeletal animations. Profile live model motion/replication before scaling the wave counts.

## Current deliverable

An asset-free, single-defender Roblox prototype with a complete simulation, server bootstrap, client controls/HUD, generated `.rbxlx`, Rojo tree and executable Luau tests. It was implemented on a Linux cloud machine without Roblox Studio. Treat Studio playtesting as the next gate. Cool RPG was not modified.

## Architecture

The suggested many-service structure is condensed where it reduces cross-service coupling:

- Shared Config / TowerDefinitions / EnemyDefinitions / WaveDefinitions / StatDefinitions are data.
- GridUtilities and PlacementRules are shared deterministic utilities; PlacementRules is only a prediction for the client.
- GameService owns the match, phase transitions, command authorization and bounded HUD snapshots.
- GridService stores occupancy, spawn/core/boundary and flood-fill connectivity.
- BuildingService owns transactions, structures, selling, paid repairs and the siege wall-collapse hook.
- NavigationService stores two reverse-Dijkstra fields per enemy profile. Topology/health-bucket revisions invalidate the shared cache.
- EnemyService owns enemies, waypoint movement, attacking obstructions, berserker aggression, summon retaliation and healer behavior.
- TowerService owns attack, income, repair, regeneration and summon-spawn timers.
- CombatService applies authoritative damage and meaningful XP/bounties. UpgradeService calculates individual stats. EconomyService handles paid repairs and generic nonnegative spending.
- SpatialService provides bucket queries. SummonService simulates nonblocking friendly units and attributes XP to their owner.
- WaveService handles composition, queue, spawn pacing, wave rewards and match completion.
- WorldService is the Roblox adapter. It creates parts and mirrors simulation state, never reads Part state to decide damage or placement.
- ServerMain is the only server entrypoint. It creates remotes, assigns one defender, rate-limits and sanitizes incoming commands, and runs a central fixed-step loop.
- ClientMain connects UIController, CameraController, BuildingController and VisualController. Selection is kept in client context and the UI module, rather than a separate service. GUI lives in PlayerGui at runtime; no manually authored StarterGui tree is required.

## Navigation contract

1. Walls and the selected boundary are permanently impassable.
2. The peaceful candidate uses a shortest cardinal route which excludes all ground towers.
3. The combat candidate uses a shortest *geometric* route which may traverse ground towers. Its estimate adds `tower.hp / (max(1, enemy.Damage − tower.Armour) × enemy.AttackSpeed)` for each obstructing tower, plus travel time.
4. If a peaceful route exists and `peaceTime <= PeacefulThreshold * combatTime`, use it. Otherwise use the combat candidate. If no combat route exists but a peaceful route does, use the latter. If both are missing, pause and retry; placement connectivity should make this unreachable during normal play.
5. The combat candidate intentionally is not a globally optimal weighted travel+fight route. A fully weighted route allowed to avoid every tower would always be no worse than the peaceful route, making the supplied 50% peaceful criterion effectively unreachable. The prototype uses a direct-corridor candidate so the requested choice has observable gameplay consequences. If product intent changes, consider searching for a combined-cost route constrained to at least one tower engagement or revising the decision threshold. Extend the route-choice tests before making that change.
6. Entire reverse fields are cached by grid revision/profile/mode, not rebuilt per enemy/frame. Enemies trace paths from their current waypoint and persist decisions for 1.5s. Ground-tower HP bucket transitions invalidate estimates; tower placement/removal/destruction, wall changes and markers invalidate topology.
7. Route/path overlays show the Walker's current spawn-to-core estimate, not every individual enemy's live path. Enemy labels and the inspector show live individual decisions and target IDs.

## Authority and lifecycle

Only the first connected player can mutate the match. Spectators receive replicated visuals and snapshots. Remote payloads are flattened to whitelisted primitive fields; finite coordinates, valid types, phase, owner, counts, budget, placement and connectivity are rechecked on the server. Token bucket: burst 40, refill 25 requests/sec. Unknown commands, client-specified money/damage/XP and arbitrary tables/Instances are discarded. No remote invokes `damageWall`.

A departed defender transfers the existing structures and match to the next spectator. If no players remain, the world is removed. Restart is allowed after victory/defeat, clears all transient simulation/visual state and resets money/progression. GUI persists because no character is spawned. All per-enemy/tower state is data; no per-enemy Heartbeat connections exist.

## Known gaps and next work

1. **Open in Studio and run TESTING.md before publishing.** GUI/camera/Part replication and remote security have not been integration-tested against Roblox APIs.
2. Tune early waves for varied viable mazes; validate the intelligence choice is fun. Tests prove rule arithmetic, not player experience or balance.
3. Implement actual knockback displacement if desired; the current stat staggers/slows. Add line-of-sight/animations/art only after the maze loop works well.
4. Profile live Roblox server and client separately with MicroProfiler and the inspector. CLI synthetic numbers exclude renderer/network overhead. Add client interpolation for 10Hz Part motion, limit billboard updates at scale, and consider smaller delta snapshots.
5. The simple summoned units phase through walls and use direct steering. They fight and have health but need richer navigation if that is part of the desired game feel.
6. Add milestone abilities to the already tracked per-tower milestone counter. No milestone abilities currently trigger.
7. Add persistence or siege only as separate work after fun/balance validation. Do not expose the internal siege boolean to clients. Multiplayer requires arenas/per-player economies/energy/ability validation, not merely enabling a second builder.
8. Camera/keyboard actions use Config.Controls; HUD prompts currently assume defaults. Mouse/touch rebinding, mobile/gamepad controls and accessibility need dedicated UI testing.

## Build and test maintenance

Run `tools/verify.py` after changes. It compiles every source, runs simulation assertions and a synthetic benchmark, then regenerates/reads the place. It never requires Roblox Studio and cannot substitute for Studio checks. Keep generated dist output synchronized with source. `tools/package.py` produces the downloadable ZIP, validates all CRCs, verifies its embedded entrypoints/sources, and writes a SHA-256 manifest. Binaries used for testing are not bundled with the game.
