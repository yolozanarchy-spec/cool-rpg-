# Testing and acceptance evidence — continuous waves/button fixes v6

The Linux build environment cannot run Roblox Studio. **Studio loading, physical lobby platforms, avatar movement, camera collision, prompts, controller/UI navigation, multiplayer remotes, live DataStore loading/leases/saves and shutdown handling remain unrun integration tests.** Compilation and simulation checks below do not establish those behaviors.

## Reproducible automated checks

Run `python3 tools/verify.py --luau-bin /path/to/official/luau/tools`. The script compiles every actual source, runs the original simulation tests, the mandatory interactive, mini-game, polish, lobby/collection and continuous-wave suites, plus actual-menu construction checks with GUI doubles, the synthetic benchmark and model catalogue checks, then rebuilds and reads the delivered XML place. It stops at a failing command and preserves its exit code. `docs/validation.txt` records the current successful command output and counts; use that file rather than an earlier prototype's test count.

- Original simulation assertions cover authority, invalid inputs, spawn/core/boundary locking, overlap and budget validation, unsealed wall connectivity, exact mounted range, protected mounts, wall collapse, the configurable 50% routing decision, navigation caching, all five tower roles, independent progression, damage/healing, repairs, selling, wave queues and victory/defeat/restart.
- `tests/update.luau` covers the new deterministic server gameplay rules. Read its named assertions and the current log for the exact executed cases; a UI existing is not counted as a passing test.
- The catalogue and XML checks compare real geometry dimensions, positions, colors, transforms, root pivots, embedded sources and the prebuilt template set. They do not run the Roblox renderer.
- The campaign queue test uses deterministic server damage to finish enemies. It validates sequencing and rewards, not a player-played campaign or balanced strategy.
- Synthetic simulation performance compares 1×/5× over the same 20 game seconds, asserts matching simulation outcomes, and excludes Roblox parts, replication, physics, avatar/control scripts, UI and controller input. It is not an FPS or supported-player-count claim. Exact median/p95/worst values are written to `validation.txt` when the benchmark executes.
- The tiny Studio ZIP is opened, checked for CRC errors and compared byte-for-byte with the built place. The source ZIP verifies every file against a SHA-256 manifest and compares its embedded place scripts with the actual included Luau sources.

Do not interpret unexecuted Studio checks as passed or skipped. No test runner suppresses failed assertions to make a report green.

## Studio acceptance checklist — unrun here

Use a fresh local test place and record both server and client **View → Output**. Open the v6 place with **File → Open from File**, then use **Play (F5)**, not Run, for the normal client. Keep the pre-update backup available.

### Character and cameras

1. Confirm a normal Roblox avatar spawns at the safe battlefield location, remains invulnerable to normal enemies and can walk, sprint and cross an enemy route without body-blocking it.
2. Switch character ↔ commander modes repeatedly before and during a wave. Record avatar position, match wave/money and selected tower: switching must not reset the match or teleport/respawn the avatar.
3. In commander mode, use the full pan/rotation/zoom range while watching the parked avatar. Commander movement must not walk the avatar. Returning to character mode must restore normal movement/camera; returning to commander must preserve its saved view.
4. Check standard character camera collision near walls, station models and towers. Check respawn/reset-camera behavior without resetting the match or ability/station cooldowns.

### Building and progression

5. Place/select each tower and wall from both cameras. Verify footprints, valid/invalid colors, attack/support-radius preview, free/paid cost, balance and protected-vs-ground status. Reject out-of-grid, marker, occupied, short-distance and fully sealed wall placements without spending money.
6. Spend all free walls, buy additional walls, remove both kinds and rebuild. Free-wall removal must restore allowance without yielding gold; paid refunds and costs must stay correct under repeated actions and fast input.
7. Drag/continue walls, cancel placement, rotate, and remove or undo walls during preparation. UI clicks and controller navigation must never place behind a panel.
8. Using a controlled pre-start progression fixture, damage/level a tower, spend its independent points, then relocate it during initial setup to ground and to an existing wall. Verify the same tower ID, XP, level, points, upgrades, HP and special state survive; money must not increase, and range must switch between full and exactly half after mount changes.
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
20. Force defeat, return to the lobby, start a fresh run and repeat after victory. Check old enemies/summons, effects, selected panels, avatar placement, mini-game sessions, buffs, shields and match-specific cooldowns all reset appropriately. Respawning alone must not reset match data.
21. Use **Test → Server & Clients** with red, blue and an extra lobby player. Confirm only participants receive battlefield state and each player receives only their own collection. Try unauthorized purchases, foreign tower actions, forged player positions, fake reward/score/damage fields, malformed numbers/tables, replayed sessions and request bursts. Code-level rejection tests do not replace this live transport test.
22. Profile 50, 100 and 200 simultaneous enemies with real models and UI using MicroProfiler. Record server/client frame time, script time, memory and replication bandwidth. Watch navigation rebuild counts, object cleanup and network traffic rather than inferring performance from a synthetic CLI test.

## Additional v4 acceptance checks — unrun in Studio

23. Construct during combat in both camera modes at every speed. Reject overlap with a living enemy, a wall on its next waypoint, and an enclosure around an active enemy without charging money or free walls. Watch enemies reroute after valid changes. Selling/relocation are initial-setup-only; there is no later solo preparation phase.
24. Reach levels 10/20/30 on each tower in a temporary Studio test fixture. Confirm three compatible fixed offers, exactly one choice per milestone, no duplicated owned ability, independent raw points and no spectator authority. Verify chain hits, +0.1 kill growth, doubled upgraded range with exact wall penalty, repairs/overclock, Banker payments and current/new sentinel benefits in engine.
25. Toggle Auto Skip before wave one: it must wait for a manual start. With it off, clear a wave and confirm the next sends immediately without leaving Combat. With it on, confirm a three-game-second overlap countdown after spawning finishes, preserved survivors, no send rewards, and final victory waiting for old stragglers. Turning it off cancels the overlap countdown; restart resets it off and speed 1×.
26. Compare 1×–5× combat: movement/spawning/attacks/summons/income/repair/buffs accelerate together, but avatar controls and mini-game timing remain usable in real time. Check actual hold repair at 5× with repeated renewal. Clear an intermediate wave midway through a scored mini-game: session/summons/buffs continue. Final victory settles only validated partial progress once; cancellation, range loss and defeat pay nothing.
27. Join from edit gallery and from Rojo with no prebuilt library. Verify all 21 native prefabs, original footprints/mount heights, village prompts/cooldowns, boundary, portal/core and no decoration blocking movement/navigation. Grid is visible only when constructing/relocating.
28. Build all 16 wall neighbor masks, mount a tower, remove adjacent walls and remove its support. Appearance updates without changing routing/immunity or losing tower progression. Inspect Brawler at levels 5/10/15/20 and after armor/damage investment. Other towers keep their base designs.
29. Inspect enemy walk/attack/death, tower recoil/crystal/gear/arm movement, critical/heal/repair/income/level/wave feedback, and station completion. Toggle all art qualities and sound during a busy wave; animation/effect counts stay bounded, clean up, and never move authoritative roots or apply damage. Verify late-streamed models and destroyed/remade towers.
30. Navigate the new milestone modal, speed/auto/quality/sound controls and portraits using a controller. Mouse/RT must not place through a modal. Recheck small/narrow viewports and scrollable stat lists; live layout and touch remain unverified.
31. Profile 1× and 5× at 50/100/200 enemies in Studio, including models, animation, pooled UI, replication and shadows. The CLI benchmark excludes these costs. Capture real screenshots only after these engine checks run; current reference PNGs are explicitly labeled renders.

The automated polish suite has 12 named tests covering these server-side invariants, including all 24 catalogue IDs/role compatibility, stable offer selection, once-only kill growth, mounted range, actual attack modifiers, role stats/current summon health, bounty/lifesteal, interest, active construction, real clocks, Auto Skip lifecycle, all wall masks and final station settlement. These assertions do not validate the visual/input engine adapters.

## Lobby/collection v5 acceptance — unrun in Roblox Studio

32. Open the new place, inspect all nine tower designs in the edit gallery, then Play. Confirm every joining/respawning avatar arrives in the separate lobby, can walk to each platform and is not teleported into an unrelated active match. Test pad activation with actual server-observed positions, jumping and stepping off/on.
33. Green starts a solo run using exactly the selected six-slot loadout. New/lobby players cannot buy towers on its battlefield. The first wave remains manual; continuous solo progression, Auto Skip, 1x-5x speed, stations and combat building work. Return clears old HUD/selection/effects/camera state and pays only actual cleared-wave meta rewards.
34. Test first-host authority from BOTH red and blue. A second client must be rejected before host confirmation. Invalid presets/foreign host actions cannot change settings. After confirmation the other side joins; a filled side rejects extras. Both Ready are required. Loadout edits are blocked while queued and during a match.
35. Cancel/disconnect the host before/after confirmation. With another queued player, that player becomes host, readiness clears and joining is locked until reconfirmed. Without one, the room clears. Check setup/open timeouts and that an active battlefield/reserved siege room cannot be overwritten by another launch.
36. In a live siege, verify agreed gold/preparation/duration, red energy/sends/cooldown/cap, absence of automatic normal-wave spawns, fixed 1x, blue building/mini-games and red's inability to mutate towers. Core destruction gives red victory, timeout blue victory, and leaving forfeits without completion payout. Results/cleanup return everyone to the lobby once.
37. On platform three, equip three distinct Sniper IDs into three slots and choose three different compatible mutations using charts. The same ID swaps rather than duplicates slots. Check replacement consumes one chart, identical reapplication/invalid roles cost nothing, missing charts/currency are rejected, and inventory portrait pagination/focus works with a gamepad.
38. Open crates and recruit specific units. Only the nine implemented towers may appear. Displayed costs and equal 1/9 crate odds must match authority; the six planned towers remain visibly unavailable. Try forged unit IDs, slots, mutation names, coin amounts, rewards, NaN, tables, request bursts and inventory-cap purchases. None may create arbitrary items/resources.
39. Place mutated units: verify actual gold cost/HP/range/output, paid-cost refunds, raw upgrade math, exact mounted range, Prodigy XP, Gambler's FOUR accessible choice cards and independent per-instance progression. Relocation/support collapse preserve metadata. Changing a lobby profile must never alter a running copied loadout.
40. Verify Pyromancer splash/refreshing burn, Cryomancer freeze/immunity, Tesla distinct-target chaining and Artillery dead zone/area damage with real visuals/health bars. Check new native models and portraits in both ground/mounted positions. Profile status work with 50/100/200 enemies, including source caps/cleanup.
41. In a separate published test experience, verify cloud load/save/rejoin, owned IDs/loadout/mutations/currency, 45-second refresh, departure/shutdown saves and concurrent-account locking. Simulate unavailable APIs and failed writes: the UI must state session-only/pending, never overwrite old cloud data with starters, and stale lease owners must fail to save. Run appropriate Studio API-access settings only for that test experience. Fake-backend tests are not live DataStore evidence.
42. Recheck all lobby/settings/inventory/attack/defense screens at supported viewport sizes, keyboard/mouse and controller. Ensure no world placement through collection/perk panels and no lobby input captured by combat bindings. Capture genuine gameplay screenshots only after these engine checks run; the included PNGs are labeled renders.

`tests/lobby.luau` adds 20 named headless tests for inventory/slot independence, costs/ownership/compatibility/caps, all eight mutation tradeoffs, server-frozen loadouts, batch-one combat, first-host locking/readiness/transfer, solo reservation, siege energy/win/forfeit/reward lifecycle, and fake-backend profile leases/failure handling. Together with the inherited 44 behavior cases and ten continuous-wave cases this is 74, plus source compilation and geometry/build checks. No visual/input test is inferred from those assertions.

## Continuous waves and label regression — Studio checks unrun here

43. Open the collection and inspect every action, unit row, mutation, catalogue, Close, purchase, paging and tower selector label. None should show the default Button caption. Check lobby queue/settings, red's send controls, combat HUD and station panels too. Verify text fits real viewports and remains readable when disabled. The CLI test constructs the actual menus and catches default labels, but cannot validate font rendering/layout.
44. Start a solo run once. Clear all twenty waves without pressing Start again and record that phase remains Combat until the terminal result. Buildings, repairs, summons, buffs, player movement and station activities must continue across clears. Initial setup remains available; there is no later preparation pause.
45. Enable Auto Skip with surviving enemies: after current spawning completes, a three-game-second countdown sends the next wave on top. Repeat at 1x/5x. Use manual Send Wave, try it while spawning and after the final wave, toggle Auto Skip off during its countdown, and try foreign/malformed/old autoStart intents. Only valid defender sends/toggles succeed.
46. Leave a slow enemy from an earlier wave alive while clearing later waves. Verify per-wave match gold, Banker rewards and collection progress pay once for actual clears; sending alone pays nothing. Final victory must wait for all remaining enemies. At the enemy cap, pending spawns wait rather than disappear. Check victory/defeat/return cleanup and reset.

`tests/continuous.luau` contains ten named behavior cases. `tests/check_ui_labels.py` executes actual menu constructors with GUI doubles, validates 87 live button captions and crate/mutation/Auto Skip callbacks, and runs a negative control reproducing the missing assignment. These are label/property/action checks, not Studio screenshots or engine integration tests.

## Reporting a failure

Record Studio version, Play vs Run, keyboard/gamepad mode, camera mode, wave, selected structure, session ID if relevant, server/client Output and a minimal reproduction. Fix the responsible adapter/service, rerun the affected automation, regenerate the actual downloadable place and repeat the failed Studio checks. Do not publish as production-ready before the relevant integration tests have passed.
