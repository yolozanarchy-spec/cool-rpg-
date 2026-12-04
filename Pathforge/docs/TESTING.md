# Testing and acceptance evidence

## Automated checks executed for this build

`tools/verify.py` runs the actual Luau source files with the official Luau CLI. It does not substitute a Python implementation of the game. `docs/validation.txt` contains the most recent successful output, including the exact synthetic benchmark result.

- All **28** Luau source files compile. Syntax compilation does not validate Roblox API behavior.
- **16 named simulation tests execute and pass**, covering idle preparation, authority rejection, invalid numeric inputs, layout locking, permanent-wall connectivity, budget/occupancy rejection, mounted range after upgrades, normal-damage immunity, authorized support collapse, 50% route decisions, shared navigation caching/invalidation, all five roles and individual XP, ground-tower destruction, healing, repairs, selling/summon cleanup, victory/defeat/restart, all 20 queues, preview agreement, forced fighting corridors, summon retaliation and wall-detour movement/core damage.
- The 20-wave queue test uses deterministic direct server damage to finish enemies. It tests wave spawning, completion and rewards; it is **not** a player-played campaign or a balance test. Separate contribution tests exercise actual tower/summon attacks.
- A synthetic 200-enemy/30-tower workload advances 200 0.1s steps and reports median, p95, worst step and shared field rebuilds. This excludes Roblox rendering, world replication, UI, physics and RemoteEvents. It is **not** a Roblox FPS or multiplayer capacity claim. One run measured roughly 0.9ms median and 8ms p95, with a 41ms worst step; consult validation.txt for the current run.
- The generated XML place is parsed back; all source strings exactly match the actual project; there is one server entrypoint, one client entrypoint and four remotes.
- The downloadable ZIP is opened and checked for CRC errors; SHA-256 hashes and the scripts embedded in its actual place file are compared against the included source.

No test cases are silently marked skipped or expected-failure. Studio-only checks below are **unrun**, not passed. No pre-existing Roblox runtime or Studio instance is available on this Linux machine.

## Version-2 model checks

The actual runtime catalogue (`tests/models.luau`) validates 14 distinct model templates and all 289 geometric parts. `tests/check_model_xml.py` reads the delivered place and separate model pack and checks part sizes/positions, canonical packed colors, orthonormal CFrames, PrimaryPart references and the visible edit-mode showcase. These checks execute in the current build. The Blender render uses this same geometry data and was visually inspected.

The existing 16 simulation tests still pass. No generated concept art is being counted as implemented geometry. The models are static native part rigs, without skeletal walking/attack animation. More part instances increase live rendering and replication cost; the pure simulation benchmark does not measure this change.

## Studio checklist — required before publication

1. Open `dist/Pathforge-3D-v2.rbxlx` in a fresh Studio place. Check that the model gallery is visible before starting. Inspect `ServerStorage → PathforgeModels` for all 14 templates. Press **Play**, verify the gallery is removed and the upgraded models appear on the battlefield, and inspect **View → Output** for both server and client errors. Confirm header, battlefield, bottom cards and planning panel appear. Confirm no avatar and no auto-started wave.
2. Test WASD, zoom limits, middle drag, 1–6, R, right-click, Escape. Ensure clicking/dragging UI never places behind it. Check at 1440×900, 1280×720 and a smaller desktop viewport. The HUD scaling and mouse-to-grid conversion require actual Roblox verification.
3. Move spawn to an orange pad; move the core; change the boundary. Try blocked entries, overlap, short separation and boundaries through structures. Every invalid attempt should explain itself without spending money. Start wave one and verify all layout controls are locked.
4. Drag a zigzag wall path slowly, turn corners and cross an existing wall. Try to seal the core. Walls should be refused without charging; preview should agree with the final server decision. Drag inputs may be ahead of the last replicated state, but accepted transactions must remain correct.
5. Place a ground Sniper and a wall-mounted Sniper. Check 80/40 range, then spend range points and check 88/44. Ensure wall mounts are labeled shielded and ground towers vulnerable. Sell a supporting wall while preserving its tower: it should drop and regain full range. Normal monsters must never damage a mounted tower or wall.
6. Use the navigation inspector and route overlay to compare an expensive obstructing Brawler with a cheap/almost-destroyed ground tower. Observe peaceful detours vs combat routing. Try a corridor whose only route goes through a ground tower. Verify destruction causes onward movement and no permanent stuck state.
7. Verify Brawler/Sniper damage and effects, Summoner sentinels/retaliation, Banker income during combat only, and Engineer health repair/XP on actual damage. A fully healthy tower should provide no repair XP. Destroy/sell a Summoner and confirm its units disappear.
8. Build two identical towers. Earn XP with one; spend points and verify only that tower changes. Verify level thresholds, bars, cap rejection, armor, regeneration, critical chance, cleave and penetration. The current Knockback modifier should stagger/slow; physical knockback is explicitly deferred.
9. Watch spawn counts, remaining counts, wave rewards, build pauses and mixed waves. Play/tune the full campaign and the last siege Tank. No campaign balance claim has been made.
10. Force defeat by letting enemies through. Restart and confirm old Parts, selections, ranges, sentinels, money, XP, queue and placement state clear. Repeat after victory.
11. Use **Test → Server & Clients**, with two clients. Only the first should build; the other should spectate. Check that the server rejects forged coordinates, unknown tower/stat names, foreign ownership, money/XP/damage commands, invalid phases, nonfinite values and spam. The code has these checks, but live RemoteEvent transport has not been exercised.
12. Disconnect the defender: the next spectator should inherit structures. Disconnect everyone and join a fresh match. Profile server/client frame time, memory, script time and replication bandwidth while watching the debug panel. This integration/capacity work remains unrun.

## When a check fails

Record Studio version, Play vs Run, server/client Output, current wave, selected structure and reproduction steps. Fix the appropriate adapter/controller rather than moving authoritative logic into the client. Rerun the Luau suite, regenerate the place and package, and repeat the affected Studio checks.
