# Configuration and extension guide

Runtime modules use Roblox Instances for `require`; pure simulation modules also accept Luau CLI file paths. Keep both forms working when adding a dependency. No client setting grants authority over server state.

## Global settings

Edit `src/ReplicatedStorage/Shared/Config.lua`, then rebuild the XML place or sync with Rojo.

- `GridSize=40`, `CellSize=4` produce the 160-stud arena. The initial spawn/core and orange pad locations are currently tuned to 40 cells in GridService/WorldService; update those when changing GridSize. The size is intentionally provisional, not an arbitrary-map editor.
- `StartMoney`, `BaseHealth`, `WallCost`, `WallHealth`, `MaxWalls`, `MaxTowers`, `MinSeparation`, `SellFraction` and `RepairCostPerHP` govern the build economy and validation.
- `PeacefulThreshold=.5` is the requested 50% time comparison. `DecisionCooldown=1.5` is seconds between voluntary route choices. Topology changes take effect at the next centered waypoint; complete flow fields are shared and cached.
- `Tick=.1` is the base real tick. The server allows at most five catch-up ticks and discards excessive lag; GameService subdivides combat time at speeds above 1× so each simulation step stays at most .1 seconds. `SnapshotInterval=.35` controls HUD snapshots. This is separate from world Part replication.
- `SpawnInterval=.9`, `MaxEnemies=250`, `WaveReward=150`, and wave index rewards control pacing. The canonical wave count is the WaveDefinitions list; the WaveCount default records the intended starting target of 20.
- `XP.Damage`, `XP.Income` and `XP.Repair` multiply actual contribution XP. Tower thresholds begin at 100 and grow by 25%; tweak this in UpgradeService if needed.
- `Camera` controls strategy pan speed and zoom limits. ContextActionService bindings for the interactive update are centralized in `InputController.lua`; edit those tables when rebinding and update HUD hints. `Config.Controls` retains legacy defaults and is only effective where a controller explicitly reads it. Mouse wheel and middle-drag behavior live in CameraController.

All costs, base health, tower health/damage, enemy rewards, spawn spacing and wave rewards are experimental.

## Towers

`TowerDefinitions.lua` contains ten playable defaults. Each has Cost, Health, Range (studs), Color (three 0–1 components), Role and role-specific numbers. Shared numeric keys found in StatDefinitions become upgradeable. New definitions need numeric defaults even for initially zero properties (e.g. Armour=0).

Brawler and Sniper use the generic damage/AttackSpeed behavior. Summoner, King, Banker and Engineer have explicit behavior branches in TowerService. Replacing Engineer with a different support type therefore needs a corresponding server behavior update, a UI build-card/key mapping change, and a world adapter visual choice. It does not require changing navigation or the economy.

Tower cards now come from six server-frozen collection slots rather than a hardcoded tower hotbar. Add future towers only when their server behavior/models/tests exist; then add them to CollectionDefinitions.Active. The 16-entry catalogue can describe planned designs without making them droppable. Never award money or damage directly from a client.

## Stats and upgrades

`StatDefinitions.lua` maps a stat name to `Step` (fraction of base per point), `Add` (flat increment), `Cap` (number of points) and optional `Min`. Examples:

- Damage = base × (1 + 0.10 × points).
- AttackSpeed = base × (1 + 0.08 × points).
- Health = base × (1 + 0.15 × points).
- Range = base × (1 + 0.10 × points), then ×0.5 if mounted.
- CritChance = base + 0.05 × points, capped at 12 points.
- SummonInterval = max(1, base × (1 − 0.07 × points)).

State is per placed tower: `id`, `owner`, `upgrades`, `level`, `xp`, `nextXP`, `points`, `targeting`, `hp`, `wall`, and `wallID`. Spending a point recomputes that tower only. Health upgrades add the increase in max HP to current HP. MilestoneService tracks pending choices independently of raw points using Config.MilestoneInterval (default 10). It applies the 24-entry role-filtered MilestoneDefinitions catalogue, never a client-selected arbitrary modifier.

## Enemies

`EnemyDefinitions.lua` has Health, Speed (studs/sec), Damage, AttackSpeed, BaseDamage, Reward and Color. Healer adds Healing and HealRange. New profiles automatically participate in cached route planning; add their name/count to waves. Add custom behavior in EnemyService when a new type needs more than those basic attributes.

Normal monsters have no callable wall-damage route. `BuildingService:damageWall(key, amount, true)` is an internal extension hook for a future server-validated siege ability. Never map the boolean directly from a remote request. It must be derived after ownership, energy, cooldown, range and ability checks.

## Waves

`WaveDefinitions.lua` is an ordered list of group lists. A group is `{enemyName, count, optionalHealthMultiplier}`. Groups interleave so healers do not all spawn after frontliners. Example:

```lua
{{"Walker", 12}, {"Runner", 5}, {"Healer", 2}}
```

The final default wave includes `{"Tank", 1, 6}`. The multiplier scales HP, bounty and boss presentation; boss leaks do triple base damage. UI counts follow the actual wave list. The sequence tests use direct server damage to isolate queue/reward/victory logic and do not prove balance.

## Appearance

`tools/create_models.py` authors the 25 native model designs. It generates `assets/models.json` and `Shared/ModelDefinitions.lua`. `ModelFactory.lua` builds those native parts or clones the matching prebuilt ServerStorage templates; `WorldService.lua` places and moves the complete models. The builder also embeds the model library and an edit-mode showcase; the renderer uses the same catalogue. Regenerate the catalogue and place after art changes. `UIController.lua` owns the palette and HUD. `VisualController.lua` produces local route/range lines and a bounded attack-trace pool. Assets are intentionally procedural. Replace visuals here without moving simulation into the visual adapter.

## Interactive-update configuration

Version 3 keeps the same five tower definitions and per-instance upgrades. New tuning lives in `Config.lua`:

- `FreeWalls=25` is a reusable match allowance. A wall records whether it consumed that allowance. Selling a free wall restores one free segment and gives no gold; selling a paid wall uses the configured paid refund. The existing `MaxWalls=80` still limits total segments.
- `Player` contains walking/sprint speed and nearby interaction/build distances in studs. Character mode uses nearby placement; commander mode uses the same authoritative placement rules over the battlefield. Client mode selection never grants money, damage or ownership.
- `Stations` maps Blacksmith, Mining and CoreCharging to grid coordinates in the utility area outside the buildable grid. Their physical centers and server distance checks must use the same values. `StationRange` controls the server's usable radius in studs. Moving the deck requires updating its generated geometry as well.
- `ManualRepair` contains healing rate, per-HP price and the short renewal timeout. A missing renewal, changed phase, lost range, full health, insufficient money or lost target must stop the channel. This is intentionally weaker than the Engineer and awards no artificial tower contribution XP.
- `Rally` defaults to a 20% attack-speed bonus, 8-second duration, 20-stud radius and 45-second cooldown. Eligibility comes from the defender's server-observed position; the cooldown belongs to the match, not a GUI or character instance.
- `MiniGames` overrides station-specific server settings such as cooldown, duration and position. The registry in `MiniGameService.lua` holds rounds, timing periods/windows and reward caps. Blacksmith rewards at most 25% damage for 20 seconds, Mining at most $100 and Core Charging at most 15 shield for 30 seconds with the starting settings. Combat must continue during all sessions.
- `PracticeMiniGames=true` enables explicit no-reward preparation practice; it is off by default when omitted. Practice does not bypass range or simultaneous-session checks and never awards money, shield, XP or buffs.
- `BuffCaps` limits additive totals per supported stat. Same-source IDs replace their previous entry; do not multiply repeated casts indefinitely. New effects must have server-owned source/target/magnitude/expiry and be cleared with match state.

Input bindings are centralized by the client input controller. Use its actual table and `Config.Controls` where read; keyboard prompt text is not itself a binding. Preserve Roblox default movement and camera controls in character mode, and sink/disable those controls in commander mode. After rebinding, test both menu focus and world actions on keyboard and controller.

### Adding another mini-game later

Add a server registry entry and its validated round/input/reward behavior in `MiniGameService`, a physical station/prompt in the world adapter, a matching entry in Config and the client presentation/input adapter. Reuse the existing session ID, range, time, cooldown, cancel and bounded-reward machinery. Do not accept a client score, reward amount, completion assertion or client-supplied elapsed time. Future attacker activities should reuse that framework with explicit server role/energy rules; basic energy-send siege is implemented, while attacker mini-games are still future work.

## Polish-v4 configuration

- `BuildDuringWaves=true` allows placement and upgrades during Combat. Selling and relocation are initial-setup-only; later solo waves never return to preparation. Reject enemy overlap/next-waypoint walls and validate all active routes before payment. Changing this flag also changes shared placement prediction and snapshots.
- `MilestoneInterval=10` selects the level spacing; visual Brawler evolution still uses 5. `MilestoneOfferCount=3` matches the three-card GUI. If increasing the offer count, update that interface too. Edit MilestoneDefinitions and server behavior together; a description alone does not implement an ability. Perks are match-owned per-tower state and are lost when a tower is sold/destroyed or a match resets.
- `AutoSkipDelay=3` is simulation seconds after a wave finishes spawning. Auto Skip overlaps surviving enemies; ordinary progression is continuous even when it is off. Auto Skip and speed reset off/1×. The toolbar sends defender-validated intents.
- `MaxSpeed=5` bounds simulation speed. The toolbar currently cycles 1–5; changing the bound requires updating that cycle and hint text. Do not scale avatar speed or station clocks with combat speed.
- Temporary combat buffs, Rally and shields use simulation seconds. Mini-game session/cooldown timing, lobby countdowns and repair-input renewal use `realTime`. Manual repair's rate and price scale with simulation time so its balance against enemy DPS remains consistent.
- Low/Medium/High quality caps local animated actors at 0/30/70 and effect traces at 18/36/60; Low hides portraits and disables global shadows. The client retains a bounded reusable pool and route dots. These are implementation limits, not performance guarantees on mobile/console.
- Native model counts exclude procedural environment, wall connections, Brawler evolution and repeated instances. Keep those visual adapters nonblocking; changing apparent silhouettes must not silently change footprint, hitbox, range or navigation.

## Lobby and collection v5

- `CollectionDefinitions.lua` owns six slots, 200 inventory units, crate/recruit/chart prices (100/100/75), ten equal-weight active outcomes (1/10 each) and the sixteen-tower staged catalogue. A catalogue entry does not make a tower playable; only Active entries may drop/recruit. New outcomes require real TowerDefinitions/TowerService/model behavior first.
- `CollectionService.fresh()` authors starter inventory/currency/charts. `LobbyService:update` pays 25 coins per solo clear and one chart every third clear. Eligible normal siege completion pays winner/other 100/40 plus a chart; forfeits do not pay. These are collection currencies, independent of match gold.
- `MutationDefinitions` sets the eight tradeoffs and compatibility. `MutationService` applies them after raw points and before milestone bonuses/mount penalty. Costs round up; refunds use recorded paidCost. Damage-only drawbacks are not selectable on Banker/Engineer. Gambler changes offer count by +1; the interface supports four cards.
- `LobbyWorld` owns plaza/station geometry around world Z=281 and server-observed positional activation. Moving pads requires updating both geometry and pad bounds. The active battlefield remains at origin. Currently one arena per server, one solo defender or a 1-v-1 siege.
- `LobbyService` validates siege presets: budget Standard/Generous, build time 30/60/90 and duration 120/180/240. Configuring expires after 120 real seconds; Open after 300. Host departure transfers and requires reconfirmation. Both participants Ready before launch. Do not accept arbitrary client money/time/player IDs as settings.
- `SiegeService` owns the red budget, send prices, cooldown and timer. Default energy 60 / cap 120 / regeneration 5, cooldown .6. Enemy prices Walker/Runner/Tank/Berserker/Healer = 10/15/40/30/35. Siege has no normal wave queue and fixes both players to speed 1x; solo retains 1x-5x.
- `StatusService` caps burn sources per enemy at four, refreshes identical sources, and handles Cryomancer's three-hit freeze with four seconds of additional immunity afterward. Artillery's MinRange is a target-selection restriction, not a new navigation obstacle.
- `ProfileRepository` receives an UpdateAsync backend, server token and real clock. The server uses store `PathforgeCollection_v1`, 180-second leases and 45-second refresh/saves. Failure to acquire/load the store must preserve the session-only path and must never overwrite existing saved data with default starters. Published DataStore integration is unrun.
- All live collection edits and match loadouts are server owned. Inventory edits are blocked while queued/playing, snapshots expose only the requesting player's collection, and client unit IDs/slots are resolved against owned frozen data. Do not add a client score, cost, reward, mutation factor or ownership assertion.

Six card slots use keys 1-6; wall is key 7. Update the seven-item radial and gamepad focus alongside any future control changes. The Loadout Hall scrolls and virtualizes model previews to 24 at once. Keep all essential controls selectable, and run the Studio controller checklist after changing layout.

## Continuous-wave v6 contracts

- Preparation exists only before the first solo start. Later clears immediately send the next wave in Combat; selling/relocation are consequently initial-setup actions. Combat building, raw upgrades and held repairs remain available.
- `AutoSkipDelay=3` is game time. At 5x its delay is .6 real seconds. Toggle `autoSkip` with a boolean; the old autoStart command is intentionally unsupported. Initial wave one still needs a manual start. Siege rejects Auto Skip.
- WaveService.records owns per-wave total/pending/cleared state, and enemies carry waveID. Changing spawning/removal must preserve that association. Do not reward by latest g.wave or declare victory while older survivors remain. Live/pending counts, enemy-cap backpressure, per-wave rewards and final cleanup must stay consistent.
- Intermediate clears preserve friendly units and mini-game sessions. Final solo victory settles validated partial station progress once. No cancellation/defeat payout was added.
- `tests/check_ui_labels.py` runs actual menu source with GUI doubles; its default TextButton.Text starts as Button to catch the reported bug. Keep the negative control and distinguish this from live Studio rendering/focus tests.

## Inventory and King v7 contracts

- `TowerGuide.lua` derives every numeric normal base stat from TowerDefinitions, using friendly labels where provided and fallback labels for new keys. Add actual behavior descriptions when making a tower playable. Values explicitly precede mutations/upgrades/mounting. King troop rows derive from RoyalUnitDefinitions; do not duplicate stat values in UI text.
- `LobbyController` owns the side-screen INVENTORY button, a four-column scrolling grid, selected 3D preview with a separate equip confirmation popup; mutations now have their own station. Cards use owned IDs, preserving duplicates and independent mutations. Recruit/crate/chart prices remain 100/100/75. Planned towers cannot drop.
- ServerMain permits inventory inspection anywhere after profile loading. Collection transactions remain blocked while queued/playing, and current matches retain their copied loadout. Opening cancels a station session without reward and stops client world input/repair; the match clock continues. Keep inspection available to both red and blue.
- King's base defaults are Cost=750, Health=300, Range=32, SummonInterval=7, SummonLimit=6, SummonHealth=80, SummonDamage=12, SummonSpeed=10, SummonAttackSpeed=1, Armour/Regen=0. Range is detection around each moving troop, with a class factor for attack range, not a circle around the placed King. Mounting/mutations/upgrades affect effective stats normally.
- `RoyalUnitDefinitions.lua` controls roster order, relative Health/Damage/Speed/AttackSpeed/Range, flat Armour and cosmetic Scale. Guard is the armoured frontline, Swordsman melee and Archer ranged. Keep Guide.roster and simulation reading this same definition. All troops deploy at grid.goal; the original Summoner still deploys local Sentinels.
- `Config.MaxSummonsPerTower=12` remains a hard per-owner cap; `MaxMarchingAllies=36` separately caps the match's Royal army. `AllyFieldBudget=4` caps new shared ally route fields per simulation step. Entry is pinned and sixteen chase destinations are cached. HP-only grid revisions must not flush these wall/boundary routes.
- Ally movement must finish cardinal waypoints before rerouting, cannot cross walls/boundary and can pass friendly ground towers. Real troop HP/armour, enemy retaliation and owner XP/perks are simulation data; never derive damage from visible parts. Removing an owner dismisses its units. Preserve class health factors when applying elite perks to existing troops.
- Construction/prediction must reject living Royal overlap, next-waypoint walls and trapped allied routes before charging. `allyMarkers` snapshots expose only marching allies needed for prediction/minimap; `allyNavBuilds` supports profiling. The King-only and bounded-army tests are mandatory alongside inherited wave/loadout tests.

## Hub and UI v8 tuning

- `HubRules.Stations` owns station names, world X/Z and server interaction ranges. Update geometry and prompts from that table; bounds live in HubRules.contains. Battle pads use LobbyWorld.pads; original Solo/red/blue first-host authority remains unchanged.
- `ServerMain` stores the current personal `menu`, validates stationOpen and transaction proximity, and sends it only to that player. Inventory is the only anywhere menu. Mutation/recruitment roles still require an editable lobby profile. Collections retain their own busy and ownership validation; client Active states are cosmetic.
- `UIStyle` owns flat lobby/prompt colors and compact mutation badges. Match UI uses that palette. `LobbyController` owns Inventory, Mutation, Recruit, Battle and Info screens, the equip overlay and catalogue overlay. Update Input/Building/Camera/MiniGame/Prompt adapters together when adding a new modal.
- `InventoryQuery.select` supports filter, kind, mutation, literal search and sort. Highest persistent level is intentionally absent because owned units have no persistent level. Card IDs must remain owned IDs, not tower kinds. Keep the 200-unit cap and 24 visible grid-portrait bound; virtualize any future expensive previews too.
- Profile booleans favorite/locked default false on sanitization. A mutation lock does not block equipping. New server actions are favorite, lockUnit, rerollMutation, swapMutation and clearMutation. Swaps cost one chart, require compatibility on both owned units and may exchange Normal. Rerolls exclude the current mutation. Clearing is free and refunds nothing.
- Recruitment receipt contains unitID/kind/source/revision for the latest purchase. It is session display data, stripped by profile sanitization. It must never trigger a second grant. Crates remain equal 1/10, with no rarity tiers.
- `EntryPool.candidates` returns up to four points based on the open boundaries and current Core/structures. LobbyService chooses the initial point before preparation. GameService's cached entryPreview drives Plan/minimap and entryChoice validates again before commit. Entry changes must stay locked after wave one; new modifiers must not surprise-switch it without a separate product change.
- Native catalogue version is 8: 25 templates / 579 parts. Four specialist models replace their earlier structures. Preserve original four-stud footprints, stats and native-only assets; update evolution offsets and portraits after geometry edits.

## V9 terrain, supplies and mode settings

- Production LobbyService launches with GenerateTerrain=true, PortalExpansion=true and a server MapSeed. Pure GameService defaults to a flat arena unless GenerateTerrain is provided, for focused fixtures. TerrainLayout may explicitly be Trees, Ruins or River in server test/config code. Clients cannot supply seeds or terrain masks. Keep the 40x40 tuning when using the supplied anchor/bridge layout.
- PortalInterval=5, PortalWarning=12 real seconds, MaxExtraPortals=4. The validated portalInterval action permits 5 or 10 before layout locks. Thresholds refer to launched waves, so Auto Skip cannot avoid expansion by retaining survivors. Active portals split existing wave queues. Siege never runs this expansion.
- BuildingDefinitions.Types contains supply cost/limit/damage/cooldown/speed. Gate=60/12; Spikes=80/12/10 damage/.8 seconds; Teleporter=120 per endpoint/8 endpoints/3 seconds; Road=15/30/1.3 speed. Walls retain Config.WallCost and the reusable free allowance; 80 combined walls/gates remains the overall permanent-structure limit.
- Build Mode is an explicit owned boolean, initially false and reset false. Placement, layout changes, sale and relocation require it. Mode does not pause the match or change clocks. Upgrade and repair authority remains unchanged. Client input/HUD visibility is never sufficient authorization.
- Grid.supplies is independent of grid.towers/grid.walls; overlaps are rejected. Saved collection/crate data does not include match supplies. Supply refunds use actual paidCost. Teleporter links are server key pairs; removing either clears the other. Royal navigation can use them, enemy navigation cannot.
- Grid.terrain is an internal keyed mask; snapshots send terrain as x/z/kind arrays and cache its static serialization. Reserved portal cells cannot host structures, and all reserved routes are included in enemy connectivity. Allied connectivity admits gates but does not depend on optional teleports. Keep prediction and server checks synchronized.
- Light terrain uses 3-4 groups and 32 maximum attempts. River uses one channel/two crossings and no added groups. Core/portal clearings and final flood checks precede creation of any 3D arena parts. WorldService's river/avatar recovery is an engine behavior requiring live Studio validation.
- Hotbar is six portrait cards with currency above, a top Core HP bar and a separate Build Mode supply tray. Best is the highest current placed level for that owned ID. It does not change placement level or profile progression. B toggles modes; Q/LB enters build radial; 7 selects Supplies.

## V10 route previews

- RoutePreviewService adds portalRoutes snapshots for the primary and all forming/active extra portals, capped by MaxExtraPortals. Legacy primary fields remain for debug/compatibility. Use Walker and the existing NavigationService fields; previewing must never spawn enemies or alter rewards.
- PortalService assigns portalID at warning creation, not list order. Keep colorIndex stable across later activations. RoutePresentation.Palette has five colors for the configured primary + four-extra limit; SharedColor is used once per common undirected edge.
- RoutePresentation.plan returns validated cardinal routes, merged segments and an all-route fingerprint. VisualController pools geometry and sixteen motes per route (80 default maximum). Low quality hides only motes; the route toggle hides all route visuals. Clear hides/reuses pools instead of leaking/destroying references.
- The origin marker height must clear the authored spawn pad. Actual Studio occlusion/style/performance remains in the acceptance checklist. This fix does not promise every enemy profile takes Walker's exact route.
- docs/ASSET-PACKS.md records compatible free-pack sources and license evidence. Await uploaded FBX/PNG/license data before integrating replacements; preserve grid footprints and server navigation independently of mesh art.
