# Pathforge developer handoff — continuous waves/button fixes v6

Continue this project rather than replacing its working defense simulation. The current deliverable is `dist/Pathforge-Continuous-v6-Studio.zip`, containing `Pathforge-Continuous-v6.rbxlx` at its root. Use the GitHub ZIP file page and its Download raw file button; raw XML links previously confused the user. `Pathforge-prototype.zip` contains the complete source project. `Pathforge.rbxlx` is the latest alias. Keep the v5 place and `/workspace/shared/Pathforge-before-continuous-v6.zip` backup until Studio regressions are checked.

The user confirmed **energy-based enemy sending** for red and **chosen mutations** from talent charts. Batch 1 adds Pyromancer/Cryomancer/Tesla/Artillery. Guardian/Necromancer/Alchemist and Trapper/Chronomancer/Mimic remain batches 2/3; catalogue entries are explicitly planned and never eligible drops. Nine towers are implemented, with 21 reusable native templates / 494 visible parts before instances and procedural art.

## Execution boundary

The Linux build verifies compilation, 74 named server behavior tests plus actual-menu label/callback tests with GUI doubles, synthetic workloads, native geometry, embedded source, XML and ZIP integrity. Roblox Studio is unavailable. Actual loading, character/pad interaction, camera/gamepad/UI behavior, RemoteEvent multiplayer transport, live DataStore operations, shutdown saving and production balance are **unrun**. Source-derived reference PNGs are Blender illustrations, never gameplay screenshots. The repo includes the full engine acceptance checklist; do that before expanding scope.

## v6 fixes and wave accounting

The lobby button helper previously accepted a text value but never assigned TextButton.Text, leaving Roblox's default “Button” caption. It now assigns every supplied label; workshop paging and tower selection also use readable text. `tests/check_ui_labels.py` executes actual lobby/workshop/combat/mini-game constructors with property-preserving GUI doubles, checks 87 live labels and important callbacks, and proves that removing the assignment reproduces the defect. These tests do not validate engine rendering/layout/focus.

WaveService now retains one record per launched wave and tags spawned enemies with waveID. It does not clear old enemies, friendly units, buffs or station sessions between waves. The first Start action begins the run; later cleared waves send the next automatically while the phase remains Combat. Start becomes a manual early send once the current spawn queue is exhausted. Auto Skip overlaps the next wave after Config.AutoSkipDelay (three game seconds), without needing previous enemies to die. Pending queues obey MaxEnemies backpressure.

Every wave pays its own match/Banker reward once, only after pending=0 and its living enemy count=0. completedWaves is a count of resolved records, not the latest wave sent; the lobby meta-reward loop uses that count. Out-of-order clears are valid. Final victory requires all configured records resolved and no remaining enemies; defeat still takes priority when the core falls. Auto Skip never pays for sending and cannot erase stragglers. Terminal/reset paths cancel the countdown. Intermediate clears emit a lightweight effect while station work continues; only final victory settles a remaining partial session.

The old autoStart/autoAt/autoRemaining fields and action/UI control were removed. Snapshots expose autoSkip, nextWaveIn, activeWaves, completedWaves and canSendNext. The UI shows active-wave count, Auto Skip countdown and manual-send readiness. The new ten-case continuous suite covers normal continuation, overlaps, out-of-order payment, final survivors, cancellation, capacity, carryover, speed/authority and collection rewards.

## Session and lobby architecture

- `LobbyWorld` builds three platforms at a separate lobby island around world Z=260. Lobby pads are detected using server-observed HumanoidRootPart coordinates, not client touch assertions. The green pad requests solo; red/blue reserve a siege side; purple opens inventory. The active defense arena remains at the original world origin.
- `LobbyService` owns a single battlefield, participant membership, the PvP room, first-arrival host authority, setup/open timeouts, readiness, frozen launch loadouts, once-only meta rewards, forfeits and return cleanup. This version intentionally supports one solo defender or one attacker/one defender. Other players stay in the workshop/lobby. It is not concurrent-arena or cross-server matchmaking.
- The first player on either siege side sets validated presets. Joining is blocked while Configuring. Confirmation opens joining; both sides must Ready before launch. Host departure transfers setup authority to the remaining player, clears readiness and closes joining until reconfirmed. A solo queue cannot overwrite a reserved siege room, and a second match cannot overwrite an active arena.
- `ServerMain` owns remotes, rate limiting, profile loading/saving, player positions/modes, avatar collision/invulnerability, phase transitions between lobby/match, fixed-step ticking, personalized snapshots and participant-only effects. The old first-connected-player spectator transfer is gone. An additional lobby player cannot mutate the active match.
- State snapshots carry `session={screen,role,mode,matchID,room,collection,inventoryOpen,saveStatus,...}`. Lobby snapshots intentionally omit battlefield state. Only actual participants receive the game's normal snapshot/effects. Never send another player's full inventory.
- ClientMain switches HUD/input context on `session.matchID` and role, clears stale selection/focus/FX on transfer, and restores normal character camera in the lobby. `LobbyController` presents settings, readiness, inventory, catalogue, mutation selection, crates, direct recruitment, save status and red's send panel. Existing UIController remains the blue/solo combat HUD.

## Collection and save contracts

`CollectionDefinitions` contains six slots, a 200-unit cap, costs, nine equal-weight active outcomes and all fifteen design records. `CollectionService` owns pure profile transactions. New players receive the original five units plus two additional Snipers, 300 Forge Coins and three talent charts. Owned IDs are account-local `u1`, `u2`, etc.; duplicates of a kind are distinct units. Equipping the same ID elsewhere swaps slots. All match launch cards are copied; live inventory changes cannot mutate the running match.

One unit holds one mutation. Charts choose a compatible mutation and replacing it consumes another chart; there is no random mutation roll or stacking. Damage-tradeoff mutations require a damaging role; Banker/Engineer use Giant/Gambler/Efficient. Collection changes are rejected while queued or participating. Crates, direct recruitment and charts spend only earned Forge Coins, with no Robux/developer-product hooks or power rarities. Planned definitions cannot drop. The inventory GUI paginates twelve portraits to keep rendered geometry bounded.

`MutationService` is the sole mutation math source. Raw stat investments are calculated first, then mutations, then milestone modifiers, then the exact 0.5 mounted range penalty; temporary buffs apply last. Damage multipliers cover summon/burn damage, attack speed includes summon attacks, and Prodigy multiplies actual contribution XP. Efficient scales affected beneficial stats, rounds some target counts down and lengthens summon intervals. Placement cost rounds up. Each tower records `unitID`, `mutation` and `paidCost`; refunds use paidCost, not an unmutated catalogue cost. Relocation/support collapse preserve these fields and all progression. Gambler adds one offer to the normal three-card milestone pool; the modal supports four cards.

`ProfileRepository` is a pure lease adapter with an injected UpdateAsync backend. `ServerMain` supplies the real DataStore `PathforgeCollection_v1`, a server GUID/token and a wall clock. Store acquisition/loading is protected so an unpublished local file can still run. Leases last 180 seconds and refresh with 45-second saves; departure/shutdown attempts release after saving. A locked account cannot open a second editable persistent session. A stale lease owner cannot overwrite a newer session. A loading failure creates explicitly session-only starters and never saves those over cloud data. Backend failures, lease ownership and sanitized save/reload behavior have fake-backend tests; actual Roblox persistence remains unrun. Local changes since the most recent successful save can be lost on a crash.

Solo clears award 25 coins once per completed wave and one chart every third clear. Eligible normal siege completion (at least 60 combat seconds and 40 energy spent) pays winner/other 100/40 coins and one chart each. Forfeits grant no siege completion reward. Only the session manager calls meta rewards; never expose client score/reward/coin/XP fields. Match gold and collection coins are separate.

## Siege simulation

`SiegeService` attaches to the existing GameService when a red/blue room launches. Blue remains the authoritative building owner. Red can call only its validated enemy-send action, in addition to normal personal camera/movement/lobby controls. Sending costs server energy, respects the 0.6-second cooldown and active enemy cap, and spawns through EnemyService. Blue cannot send; red cannot place/upgrade/repair or claim defender mini-games.

Agreed presets are $2,000/$3,000 starting gold, 30/60/90 real seconds of preparation and 120/180/240 game seconds of combat. Red starts with 60 energy, regenerates 5/second during combat and caps at 120. No normal wave queue runs in siege. The core falling gives red victory; the timer expiring gives blue victory. Speed is fixed at 1x for both players; auto-wave actions are rejected in siege. Defender can start preparation early. A participant leaving a running match forfeits; everyone still present returns after 45 result seconds if they do not return manually.

Do not add normal PvE spawns to SiegeService accidentally. WaveService delegates its update to siege only for that mode. Normal solo wave behavior and all existing regression tests remain.

## Existing defense services

- Shared Config/TowerDefinitions/EnemyDefinitions/WaveDefinitions/StatDefinitions define base tuning; Collections/Mutations/Milestones are separate data.
- GameService owns match state, player positions, server action validation, simulation/real clocks, repairs/Rally and snapshots. BuildingService owns purchases, free/paid walls, selling, identity-preserving relocation and the internal siege wall-collapse hook.
- GridService stores occupancy and checks connectivity. PlacementRules predicts client previews; it is never authoritative. Combat construction rejects living-enemy overlap, next-waypoint walls and disconnected active enemies/spawn before charging. Selling/relocation are initial-setup-only after continuous solo progression removed between-wave preparation.
- NavigationService caches reverse path fields. SpatialService rebuilds query buckets centrally. EnemyService handles movement/obstructions/retaliation/healing; SummonService uses simplified nonblocking steering and credits contribution to its owner.
- TowerService implements attacks, income, repairs, summons and milestone attack modifiers. CombatService applies actual damage/XP and once-only kill rewards. UpgradeService calculates independent raw points plus mutations/milestones.
- StatusService updates burns centrally (at most four sources per enemy, refresh rather than stack) and applies Cryomancer chill/freeze with a post-freeze immunity window. Frozen enemies skip movement and attacks. Pyromancer splashes/burns, Tesla chains to distinct targets and Artillery filters its minimum firing range before targeting, then splashes. Shell damage is immediate; trajectory is cosmetic.
- BuffService caps/replaces temporary sources and core shields. MiniGameService validates physical range, sessions, clocks, rounds and bounded rewards for Blacksmith/Mining/CoreCharging. Intermediate wave clears preserve active sessions. Final solo victory settles only already validated partial progress; canceled/range-lost/timed-out/defeated sessions do not pay.

## Clock contracts

Game:update receives real dt once. It advances realTime and mini-games once, then subdivides combat dt×speed into steps no larger than Config.Tick. Simulation time governs movement, spawning, damage, income, repairs, buffs and Rally. Real time governs station windows/cooldowns, repair-input renewal and lobby timers. Auto Skip uses simulation time. Never multiply dt again in ServerMain or a service.

Solo speed is an integer 1–5, initial setup stays normal speed, and the first wave starts manually. After that it stays in Combat until victory/defeat, sending the next wave immediately when all current enemies are resolved. Auto Skip is off at reset; when enabled it overlaps the next wave three simulation seconds after spawning finishes. Siege fixes speed at 1x and rejects Auto Skip. Restarting through the live UI returns to the lobby; GameService's lower-level reset still exists for direct simulation tests.

## Navigation contract

1. Walls and the chosen boundary are impassable to normal enemies.
2. The peaceful candidate is a shortest cardinal route excluding ground towers.
3. The fighting candidate is a shortest geometric corridor allowed through ground towers. Its estimate adds tower health / effective attack DPS for each obstruction to travel time.
4. Choose peaceful if `peaceTime <= PeacefulThreshold * combatTime`; otherwise fight. Fall back when only one candidate exists. Placement prevents complete permanent enclosure.
5. This is deliberately not a globally optimal combined-cost route: that route could always avoid every tower, making the requested 50% peaceful threshold practically unreachable. Preserve the explicit corridor comparison unless product intent changes; extend route-choice tests before replacing it.
6. Reverse fields are cached by topology/health-bucket revision and enemy profile, not searched per enemy/frame. Re-evaluate at centered waypoints. Previews show Walker's estimated spawn-to-core path, not every enemy's actual path.

## Visuals and input

`tools/create_models.py` authors 21 native designs and emits JSON + Shared.ModelDefinitions. ModelFactory clones prebuilt ServerStorage templates or constructs them when Rojo lacks the library. WorldService mirrors simulation models and procedural walls/evolution without deriving damage/navigation from Parts. Brawler evolves visually at 5/10/15/20 with armor/damage details; other evolution families remain future work.

ArtController uses one bounded local posing loop, skips models without animated parts and expires hit-pose keys. Low/Medium/High caps animation at 0/30/70 models. VisualController pools traces/route motes and resets between lobby/match. PortraitController uses source geometry. Models are anchored part rigs, not skeletal animations. Audio is built-in feedback with pitch variations. Native model counts exclude repeated instances, lobby/environment, connecting walls and evolution.

InputController allows normal Roblox walking in the lobby; View/Select focuses the relevant lobby/collection/attack panel. Blue/solo use six card keys 1–6 plus wall key 7 and a seven-item radial. Mouse/RT placement is disabled for red/lobby and through modal UI. The four-card milestone modal supports Gambler. Controller focus, scroll navigation, viewport sizes and actual engine behavior must still be tested.

## Recommended next work

1. Run Studio's Solo Play and Server & Clients with red, blue and an extra lobby player. Fix real loading/pad/UI/controller/replication issues, then verify published DataStore save/rejoin and failure handling. Record Output and genuine screenshots.
2. Balance starting charts/coins, nine tower roles, mutation tradeoffs, milestones, energy and survival time. Play full solo runs and complete sieges; headless queue completion is not balance evidence.
3. Profile real models/UI/server/replication and save budgets at 1x/5x. Independent arenas or reserved-server routing should be a separate architecture update if simultaneous matches are needed.
4. Implement batch 2 (Guardian/Necromancer/Alchemist) with actual distinct server behavior and tests before adding them to Active. Then batch 3 (Trapper/Chronomancer/Mimic). A catalogue label is not an implemented tower.
5. Expand model evolution, original audio and sentinel steering after regressions pass. Larger teams, persistence migrations, real knockback, attacker mini-games, events and ranked play are separate work.

Run tools/verify.py, regenerate delivered places, package with CRC/source/hash checks, and verify the published GitHub ZIP before handing it back. The old handoff/ ZIP/prompt are archived v3; this document and the current README are authoritative for v6.
