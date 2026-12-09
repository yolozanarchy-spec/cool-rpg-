# Current implementation and boundaries

- Roblox Studio/Luau game, named **Pathforge**. The older web/itch.io idea was parked. Project folder is `Pathforge` on branch `pathforge-prototype`, not the initial `main` revision.
- Code revision: `3a54ee9bea06430ff51714f6dfe049cfb1ef7f79`. The handoff images do not prove live Studio acceptance.
- The latest design direction is navy/gold fantasy menus and a castle lobby. It supersedes the earlier plain-color direction. Keep the current character models; use the supplied pack for animations only. Do not substitute Quaternius character meshes.

## Menus and navigation

Sidebar: Lobby, Battle, Loadout, Mutations, Recruit and Help. Free lobby players can quick-travel to server-selected points near the station and open its menu. Travel is blocked during a queue/match; inventory inspection remains available in both. The server still checks station proximity and action authority.

Loadout uses a four-column scrolling inventory with search/filter/sort, duplicate owned IDs, favorite/mutation locks, a selected-unit preview, behavior description and normal base stats. The six cards in Equip are six slots in the current loadout, **not six saved loadout presets**. Inventory supports 200 owned units and caps grid portraits at 24. Levels shown in combat belong to placed towers for that match; there is no persistent collection level or power rarity.

Mutation Shrine has eight real mutation definitions: Farsighted, Heavy Hitter, Berserker, Giant, Prodigy, Gambler, Overcharged and Efficient. **Read MutationDefinitions.lua for exact benefits/drawbacks. The concept-image text is not the implemented balance.** One mutation per owned unit; duplicates can differ. Chosen application/replacement, random compatible reroll, swap and clear are implemented, with saved per-unit locks.

Recruitment uses earned Forge Coins: random tower crate 100, direct recruit 100, talent chart 75. Charts are purchasable at the Shrine or Recruitment. Crates give one of ten playable towers with equal 1/10 odds; they do not randomly grant chart rewards. No Robux hooks, gem currency or purchase-plus buttons are implemented.

## Towers and progression

Ten playable towers: Brawler, Sniper, Summoner, Banker, Engineer, Pyromancer, Cryomancer, Tesla, Artillery and King. Six planned catalogue entries: Guardian, Necromancer, Alchemist, Trapper, Chronomancer and Mimic. Planned entries do not drop and their mechanics are not live.

The Summoner creates local sentinels. **King** sends Guard, Swordsman and Archer troops from the current Core/heart. They have real health/armour, move around obstacles, fight enemies and credit their King. Per-owner and global Royal caps exist. Do not conflate King with the planned Necromancer.

Placed towers have independent match XP, raw stat points and server-selected milestone abilities at level intervals (default 10). The milestone pool currently has 24 definitions, filtered by compatibility; normal offers have three choices, Gambler adds one. Examples include chain shots, per-kill damage and doubled range. Progress resets between matches.

## Combat and construction

Solo starts once with START RUN. No between-wave preparation gaps follow. Clearing sends the next wave immediately. **Auto Skip** overlaps the next wave three game seconds after spawning ends; manual Send Wave also overlaps. Solo speed is 1x–5x. Building during waves is allowed only in explicit Build Mode; selling/relocation keep their existing preparation restrictions.

Six equipped slots plus Wall, Allied Gate, Spikes, Teleporter and Road supplies. Gates pass friendly Royal troops and block enemies; spikes damage passing enemies; paired teleporters and roads help allies. Server connectivity checks protect current and reserved portal routes. Normal enemies cannot destroy walls; mounted towers retain the half-range rule.

Light seeded terrain adds 3–4 tree/rock/ruin groups, or one river with two bridge crossings. Core and portal clearings/connectivity are protected. Extra random interior portals form after 5/10-wave thresholds, with a **12-real-second** warning even at 5x, up to four extras. They share the existing wave budget. Every active/forming portal has a route preview; dormant sockets stay uncluttered. Route colors/shared segments and an 80-mote cap are implemented.

Three station mini-games: Blacksmith timing, Mining node reaction and Core Charging sequence memory. Combat continues while working. The server owns the session, clock, scoring and rewards.

## Lobby/PvP/save limits

Native castle courtyard: central crystal, blue battle portal, Loadout Hall, purple Shrine, recruitment shop/chest, flags, lights, cliff rim and waterfalls. Original station/pad coordinates remain; see the map. One active battlefield per server. Solo is one defender; siege is **one red attacker versus one blue defender**. First arrival controls settings, joining stays locked until confirmation, then both ready. Red spends energy to send enemies; siege speed is fixed at 1x. Co-op, concurrent arenas and ranked play remain future work.

DataStore profile saving uses server leases and explicit session-only fallback. It needs a published experience/access; live operations remain untested here. Never overwrite a cloud profile with a failed-load starter fallback.

Character motion adapts actual pack clips to six rigid native body groups (Idle/Walk/Run/Punch/Slash/Shoot/PickUp); it does not require animation IDs. Elbows/knees are approximated and death motion is not wired. Scenery mesh/icon APIs are optional and retain native fallback; the castle architecture is native. Full details are in the copied docs.

## Files to inspect first

| Area | File |
|---|---|
| Hub layout / menu flow | src/StarterPlayer/StarterPlayerScripts/LobbyController.lua |
| Theme / portraits | UIStyle.lua and PortraitController.lua beside it |
| Combat / inspection / milestones | UIController.lua beside it |
| Mini-games / prompts | MiniGameController.lua and PromptController.lua |
| Physical lobby | src/ServerScriptService/Services/LobbyWorld.lua and LobbyDecor.lua |
| Travel / station authority | src/ReplicatedStorage/Shared/HubRules.lua and ServerMain.server.lua |
| Stats / descriptions / mutations | src/ReplicatedStorage/Shared/*Definitions.lua and TowerGuide.lua |
| Saving / collections | Services/ProfileRepository.lua and CollectionService.lua |
| Waves / portals / routes | Services/WaveService.lua, PortalService.lua, RoutePreviewService.lua; client VisualController.lua |
| Native motion | client ArtController.lua; Shared/CharacterMotion.lua and NativeAnimationClips.lua |

## What was actually checked

The v12 build compiled 78 runtime Luau sources and passed 141 named gameplay cases. Actual menu constructors/actions were tested with GUI doubles (443 live button labels); route, character and mesh/image adapters have separate checks. Place XML, embedded sources, geometry and downloadable ZIP hashes were checked. These are **not** live Studio UI, physics, replication, DataStore or animation tests. Browser reconstructions add handoff visibility only; they do not validate engine text metrics/lighting/layout.

Next: open the actual place in Studio, capture genuine screenshots of these states, check viewport/gamepad layouts and fix observed issues in the Roblox source. Replace the reconstruction images with those real captures when available. Preserve the gameplay/collection contracts while polishing presentation.
