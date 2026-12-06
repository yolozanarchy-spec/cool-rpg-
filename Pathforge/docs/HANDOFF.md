# Pathforge developer handoff — polish v4

## Version 2: native model implementation

Actual native model geometry replaces the plain placeholders. `tools/create_models.py` writes a shared catalogue in `assets/models.json` and `Shared/ModelDefinitions.lua`; `ModelFactory` instantiates it, or clones prebuilt templates from `ServerStorage.PathforgeModels`. WorldService moves complete Models via PivotTo (including boss scaling), preserves the gameplay cell coordinates and remounts dropped towers. `tools/build_place.py` embeds a visible edit-mode showcase, a prebuilt 17-model library and a separate .rbxmx asset pack. The gallery is removed only in Play by WorldService. Rojo startup falls back to runtime model construction if prebuilt ServerStorage assets are absent.

The upgraded render is generated from the same geometry; the earlier AI concept art is not the implemented model set. Tests cover both the catalogue and exported geometry; Studio integration is still unrun. Part rigs now have bounded client cosmetic posing, but no skeletal animation. Profile live model motion/replication before scaling the wave counts.

## Current deliverable

This update extends the existing five-tower prototype rather than restarting it. The inherited v3 implementation includes the normal playable Roblox avatar, character/commander camera modes, centralized keyboard/gamepad input, compact HUD and selectable build menu, physical interaction stations, a reusable wall allowance, tower relocation, manual paid repair, Rally, three validated mini-games and expiring effects. Exact executed checks are in `docs/validation.txt`. Live Roblox Studio/controller/UI testing is unavailable on the Linux build machine and remains a release gate.

The compact download is `dist/Pathforge-Polish-v4-Studio.zip`, containing `Pathforge-Polish-v4.rbxlx` at its root. Use a ZIP link for users because raw XML links can display text in a browser. The full source archive is `Pathforge-prototype.zip`. Older v2/v3 standalone place files remain in `dist`; an exact pre-update backup was created outside the checkout at `/workspace/shared/Pathforge-before-polish-v4.zip` before editing. Keep it until Studio regression checks are complete.

## v4 implementation and clock contracts

- Exactly five tower types remain. MilestoneDefinitions contains 24 implemented abilities with role filters; MilestoneService chooses up to three unique offers every configurable 10 levels, validates ownership/offered IDs, and applies permanent per-tower match state. Raw stat points remain separate. Claimed IDs are never offered again; crossed milestones queue. Soul Harvest adds 0.1 Damage per credited kill once, after actual damage is resolved. Never accept a client list of offers or kill credit.
- Chain/splash/volley/slow live in TowerService; Giant Slayer/Finisher/lifesteal and credited-kill hooks live in CombatService. Banker interest/dividends resolve once on wave clear. Engineer overclock uses one refreshed recipient source. Ancient Guardians also updates existing living owned sentinels. Summon limits stay capped by Config.MaxSummonsPerTower; do not spend raw limit points beyond the effective cap.
- Combat placement uses Game:canBuild. BuildingService rejects overlap with living enemy centers and next-waypoint walls, then verifies reachability from spawn and every active rounded enemy cell before payment. Client PlacementRules mirrors this as a prediction. Selling/relocation stay Preparation-only. Tower IDs, perks and kill growth survive relocation.
- Game:update receives real dt once. It advances realTime and MiniGameService once, then subdivides combat dt×speed into steps no larger than Config.Tick. Simulation time governs movement, spawn, damage, income, repairs, buffs and Rally. Real time governs station rounds/cooldowns, repair-hold renewal and auto-start countdowns. Do not multiply dt again in ServerMain or a service.
- Auto-start is off at reset, never starts wave one, waits AutoStartDelay real seconds after later clears, and stops at victory/defeat. Defender speed is an integer 1–MaxSpeed (default 5); preparation stays normal speed. Invalid, NaN, infinite and foreign-player speed commands are rejected.
- MiniGameService:waveComplete settles only already server-scored progress while still in Combat. Other cancellation paths grant nothing. Client animation uses the mini-game snapshot's real clock, rather than match simulation time.

## v4 visual adapters

EnvironmentService creates original nonblocking scenery and lighting; navigation never queries decorative Parts. WorldService uses WallVisuals' 16 neighbor masks and caches wall rebuilds. ModelFactory.evolve decorates Brawler at levels 5/10/15/20 and on armor/damage investments without changing combat stats. Other tower evolution families are deliberately future work.

ArtController owns one bounded local animation loop, skips models without animatable parts and caps active cosmetic models at 0/30/70 for Low/Medium/High. Root transforms and authoritative state are untouched. VisualController pools 60 traces and 16 route markers with lower quality budgets; PortraitController builds the five ViewportFrame portraits from the native catalogue. Local quality also controls shadows/portraits. Audio is a built-in cue with pitch variations, not an original soundtrack. Live Roblox engine behavior is unrun.

The source-derived before/after renders are in previews/. The v4 field is an illustrative, separately funded $10,000 test layout using real server placement and navigation, not a default saved match. No image is represented as a Studio screenshot. The older handoff/ ZIP and prompt are archived v3; this document is current.

## Architecture

The suggested many-service structure is condensed where it reduces cross-service coupling:

- Shared Config / TowerDefinitions / EnemyDefinitions / WaveDefinitions / StatDefinitions are data.
- GridUtilities and PlacementRules are shared deterministic utilities; PlacementRules is only a prediction for the client.
- GameService owns the match, phase transitions, authorization, server-observed player cell positions, mode/ability/repair state and bounded HUD snapshots. Simulation time advances at normal speed in preparation and at the selected speed in combat; a separate real-time clock owns station sessions/cooldowns, hold renewal and auto-start countdowns.
- GridService stores occupancy, spawn/core/boundary and flood-fill connectivity.
- BuildingService owns transactions, free-vs-paid walls, refunds, progression-preserving tower relocation, structures, selling, paid repairs and the siege wall-collapse hook.
- NavigationService stores two reverse-Dijkstra fields per enemy profile. Topology/health-bucket revisions invalidate the shared cache.
- EnemyService owns enemies, waypoint movement, attacking obstructions, berserker aggression, summon retaliation and healer behavior.
- TowerService owns attack, income, repair, regeneration and summon-spawn timers.
- CombatService applies authoritative damage and meaningful XP/bounties. UpgradeService calculates individual stats. EconomyService handles paid repairs and generic nonnegative spending.
- SpatialService provides bucket queries. SummonService simulates nonblocking friendly units and attributes XP to their owner.
- WaveService handles composition, queue, spawn pacing, wave rewards and match completion.
- BuffService owns source IDs, targets, additive capped factors, replacement/refresh rules and expiration. Core shield absorption happens before base-health damage. Never overwrite base tower stats to apply a temporary effect.
- MiniGameService is the shared registry/session framework. It owns IDs, station/range checks, rounds, server timing, score, reward bounds, cooldowns, cancellation and optional no-reward practice. Registered extensions can reuse this infrastructure; only Defender activities are integrated in this update.
- WorldService is the Roblox adapter. It creates parts and mirrors simulation state, never reads Part state to decide damage or placement.
- ServerMain is the only server entrypoint. It creates remotes, assigns one defender, configures avatars/collision groups/invulnerability/safe spawn, observes physical positions, anchors the character in commander mode, validates mode-dependent construction range, sanitizes/rate-limits requests and runs the centralized fixed-step loop.
- ClientMain connects camera, input, building, mini-game, HUD and local visual controllers. The normal Roblox PlayerModule owns character movement/camera when active; commander mode disables those movement controls and uses the saved strategy view. InputController routes ContextActionService actions according to world/radial/mini-game context. UI lives in PlayerGui at runtime and essential buttons are selectable; controller-emulator/device testing remains unrun.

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

A departed defender transfers the existing structures and match to the next spectator. If no players remain, the world is removed. Restart is allowed after victory/defeat, clears all transient simulation/visual state and resets money/progression. GUI persists independently of character respawn. Respawning does not create a new match or reset station/ability cooldowns. All per-enemy/tower state is data; no per-enemy Heartbeat connections exist.

## Interaction and reward authority

The avatar does not enter the navigation grid occupancy. Collision groups and invulnerability isolate player traversal from normal waves. Mode changes preserve physical position; the server, rather than a client-reported position, controls range checks and the commander anchor. Client preview colors are predictions only.

A free wall records its origin. Selling it returns allowance, never gold; paid walls retain their paid refund rule. Relocation changes the grid entry for the same tower object and updates support references/effective range without resetting HP/progression or crediting money. Existing navigation still invalidates on relevant changes.

Manual repair uses a short server renewal deadline and a rate/cost/range check every central tick. The client cannot heal by sending an amount or earn contribution XP through needless repairs. Rally captures eligible tower IDs around the server-observed character and stores one expiring attack-speed source with a match-owned cooldown.

Mini-game inputs are intents, not scores. A server-owned session ID identifies one active activity; each node/strike is checked against the server's current round and clock. Forged scores, old sessions, duplicate inputs and early/late inputs do not award arbitrary resources. Blacksmith damage, Mining cash and Core Charging shields have bounded calculation paths. Cancellation, leaving range, timeout and defeat grant nothing. Normal wave completion settles already validated partial progress before switching out of Combat; it cannot accept additional inputs afterward. Studio latency behavior still needs testing; server validation is not a claim that a local timing/memory task cannot be automated.

`PracticeMiniGames=true` is a developer preparation-only mode. The normal station path derives practice on the server from config/phase and grants no rewards. Do not expose a client boolean that turns arbitrary sessions into rewarded completions.

## Known gaps and recommended next phase

1. **Run the full Studio checklist first.** Verify avatar/camera transitions, UI/default-control conflicts, real ProximityPrompts, controller focus, live remote rejection, respawn and cleanup. Compilation and headless simulation do not validate those Roblox integration points.
2. Playtest the maze decision and active-wave activity pacing. Tune free walls, early waves, walk distances, repair cost, minigame latency tolerance and Rally. Normal wave completion settles validated partial station progress; latency and short-wave pacing still need playtesting. The automated campaign queue test is not game balance evidence.
3. Profile 50/100/200 live enemies separately on server/client. Synthetic numbers exclude model replication, physics and GUI. Consider client interpolation/delta snapshots before expanding simultaneous counts.
4. Improve sentinel steering and real knockback only after regression checks. Current sentinels phase through structures, and the Knockback stat is stagger/slow. Skeletal animation, richer sounds and effects can remain replaceable cosmetics.
5. Keep the exactly-five starting types and independent points. The 24 milestone abilities are implemented; expanding the pool and other four model-evolution families can follow after balance testing. A full character/class/combat system remains future work.
6. Add persistence or attacker mode as separate work. Reuse MiniGameService's session machinery, but introduce server-validated roles, camps, energy and siege abilities before exposing any wall damage to clients. Full attacker-vs-defender, co-op and ranked play are not implemented.
7. Add touch and accessibility testing. Implemented controller bindings/selectable UI still require emulator/physical-device verification and viewport/focus tests.

## Build and test maintenance

Run `tools/verify.py` after changes. It compiles every source, runs simulation assertions and a synthetic benchmark, then regenerates/reads the place. It never requires Roblox Studio and cannot substitute for Studio checks. Keep generated dist output synchronized with source. `tools/package.py` produces the downloadable ZIP, validates all CRCs, verifies its embedded entrypoints/sources, and writes a SHA-256 manifest. Binaries used for testing are not bundled with the game.

## Recommended next work

Run the Studio acceptance checklist and fix actual camera/input/UI/animation integration failures first. Then playtest milestone pacing and 1×/5× economy/combat balance; the exponential XP curve may make later milestones rare. Profile real server/client frames and replication before raising enemy limits. Expand tower evolution and bespoke audio after the maze-and-enemy decisions feel good. Save persistence, co-op, events, sandbox and attacker mode for separate updates rather than changing the validated core all at once.
