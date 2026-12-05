# Testing and acceptance evidence — interactive update v3

The Linux build environment cannot run Roblox Studio. **Studio loading, normal avatar movement, engine camera collision, ProximityPrompt input, controller navigation, UI layout and live RemoteEvent transport remain unrun integration tests.** Compilation and simulation checks below do not establish those behaviors.

## Reproducible automated checks

Run `python3 tools/verify.py --luau-bin /path/to/official/luau/tools`. The script compiles every actual source, runs the original simulation tests, the mandatory interactive-update suite, the synthetic benchmark and model catalogue checks, then rebuilds and reads the delivered XML place. It stops at a failing command and preserves its exit code. `docs/validation.txt` records the current successful command output and counts; use that file rather than an earlier prototype's test count.

- Original simulation assertions cover authority, invalid inputs, spawn/core/boundary locking, overlap and budget validation, unsealed wall connectivity, exact mounted range, protected mounts, wall collapse, the configurable 50% routing decision, navigation caching, all five tower roles, independent progression, damage/healing, repairs, selling, wave queues and victory/defeat/restart.
- `tests/update.luau` covers the new deterministic server gameplay rules. Read its named assertions and the current log for the exact executed cases; a UI existing is not counted as a passing test.
- The catalogue and XML checks compare real geometry dimensions, positions, colors, transforms, root pivots, embedded sources and the prebuilt template set. They do not run the Roblox renderer.
- The campaign queue test uses deterministic server damage to finish enemies. It validates sequencing and rewards, not a player-played campaign or balanced strategy.
- Synthetic simulation performance excludes Roblox parts, replication, physics, avatar/control scripts, UI and controller input. It is not an FPS or supported-player-count claim. Exact median/p95/worst values are written to `validation.txt` when the benchmark executes.
- The tiny Studio ZIP is opened, checked for CRC errors and compared byte-for-byte with the built place. The source ZIP verifies every file against a SHA-256 manifest and compares its embedded place scripts with the actual included Luau sources.

Do not interpret unexecuted Studio checks as passed or skipped. No test runner suppresses failed assertions to make a report green.

## Studio acceptance checklist — unrun here

Use a fresh local test place and record both server and client **View → Output**. Open the v3 place with **File → Open from File**, then use **Play (F5)**, not Run, for the normal client. Keep the pre-update backup available.

### Character and cameras

1. Confirm a normal Roblox avatar spawns at the safe battlefield location, remains invulnerable to normal enemies and can walk, sprint and cross an enemy route without body-blocking it.
2. Switch character ↔ commander modes repeatedly before and during a wave. Record avatar position, match wave/money and selected tower: switching must not reset the match or teleport/respawn the avatar.
3. In commander mode, use the full pan/rotation/zoom range while watching the parked avatar. Commander movement must not walk the avatar. Returning to character mode must restore normal movement/camera; returning to commander must preserve its saved view.
4. Check standard character camera collision near walls, station models and towers. Check respawn/reset-camera behavior without resetting the match or ability/station cooldowns.

### Building and progression

5. Place/select each tower and wall from both cameras. Verify footprints, valid/invalid colors, attack/support-radius preview, free/paid cost, balance and protected-vs-ground status. Reject out-of-grid, marker, occupied, short-distance and fully sealed wall placements without spending money.
6. Spend all free walls, buy additional walls, remove both kinds and rebuild. Free-wall removal must restore allowance without yielding gold; paid refunds and costs must stay correct under repeated actions and fast input.
7. Drag/continue walls, cancel placement, rotate, and remove or undo walls during preparation. UI clicks and controller navigation must never place behind a panel.
8. Damage and level a tower, spend its independent points, then relocate it in preparation to ground and to an existing wall. Verify the same tower ID, XP, level, points, upgrades, HP and special state survive; money must not increase, and range must switch between full and exactly half after mount changes.
9. Ground towers remain attackable. Mounted towers and ordinary walls remain immune to normal enemies. Selling/authorized destruction of the support wall must preserve/drop the tower and invalidate navigation appropriately.

### Active-wave actions and mini-games

10. Hold manual repair near a damaged tower during combat. Verify limited healing and payment, stopping on release/cancel, moving away, full health, insufficient funds, tower destruction and match end. Engineer repair should still be useful and no actor should earn XP for unnecessary healing.
11. Use Rally near several towers. Verify only eligible nearby towers receive the configured attack-speed bonus, its expiration and cooldown are visible and the cooldown survives camera switching/respawn. Repeated activation must not stack indefinitely.
12. Visit Blacksmith during a live wave: complete five timing strikes, try early/late/missing strikes, and inspect the bounded temporary damage reward and station cooldown. Enemy movement and tower attacks must continue throughout.
13. Visit Mining: use the same node controls on keyboard and controller, including wrong/missed inputs. Verify displayed score is informational and the server awards only its validated bounded reward.
14. Visit Core Charging: follow the increasing sequence; try incorrect/out-of-order/early/late inputs. Verify the temporary shield absorbs core damage before health, never exceeds its cap, and expires after the configured duration.
15. Try starting a second station session, leaving interaction range, canceling, dying/resetting the avatar, switching modes, replaying an old session ID, sending a client score and spamming inputs. These must not duplicate rewards or reset cooldowns. Preparation practice, if enabled, must award nothing.

### Interface and controller

16. Check 1920×1080, 1440×900, 1280×720, a narrow desktop window and an ultrawide aspect ratio. The compact HUD, inspection panel, temporary buffs, ability cooldowns, progress and minimap must remain readable without blocking essential actions. Hidden preparation/debug panels must not leave invisible input blockers.
17. In Studio's controller emulator and, when possible, on a real gamepad, perform every essential task without a mouse: camera switch, radial selection, place, rotate, cancel, interact, repair, Rally, start wave, tower inspection, upgrade, target choice, sell, relocate, mini-games and restart. Test D-pad focus, selection return after closing a modal, input-device hint changes and conflicts with Roblox default controls.
18. Normal enemy labels must show useful health feedback rather than permanent developer route strings. Toggle debug to inspect enemy/target state and performance counters without granting gameplay authority.

### Regression, lifecycle and performance

19. Test wave spawning/mixed types, intelligent detours/fighting corridors, healing, summons, Banker income during combat only and Engineer repairs. Play/tune all 20 waves and the last siege Tank. Automated queue completion is not balance testing.
20. Force defeat, restart and repeat after victory. Check old enemies/summons, effects, selected panels, avatar placement, mini-game sessions, buffs, shields and match-specific cooldowns all reset appropriately. Respawning alone must not reset match data.
21. Use **Test → Server & Clients** with a defender and spectator. Try unauthorized purchases, foreign tower actions, forged player positions, fake reward/score/damage fields, malformed numbers/tables, replayed sessions and request bursts. Code-level rejection tests do not replace this live transport test.
22. Profile 50, 100 and 200 simultaneous enemies with real models and UI using MicroProfiler. Record server/client frame time, script time, memory and replication bandwidth. Watch navigation rebuild counts, object cleanup and network traffic rather than inferring performance from a synthetic CLI test.

## Reporting a failure

Record Studio version, Play vs Run, keyboard/gamepad mode, camera mode, wave, selected structure, session ID if relevant, server/client Output and a minimal reproduction. Fix the responsible adapter/service, rerun the affected automation, regenerate the actual downloadable place and repeat the failed Studio checks. Do not publish as production-ready before the relevant integration tests have passed.
