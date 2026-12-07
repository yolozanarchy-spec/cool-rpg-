# Pathforge — castle lobby and navy/gold menus v12

The hub and menus now follow the supplied fantasy references: navy panels, gold borders, serif headings, larger model cards, a six-slot equip dialog and a clearer Mutation Shrine. Sidebar navigation travels to real stations. The lobby is a floating castle courtyard with a central crystal, blue portal, Loadout Hall, purple Shrine and Recruitment Workshop. Existing characters and their adapted animations remain.

**[Get the Roblox Studio ZIP on GitHub](https://github.com/yolozanarchy-spec/cool-rpg-/blob/pathforge-prototype/Pathforge/dist/Pathforge-Lobby-v12-Studio.zip)** → click **Download raw file ↓** or **View raw**.

1. Extract the ZIP.
2. In **Roblox Studio → File → Open from File**, open **Pathforge-Lobby-v12.rbxlx**.
3. Press **Play (F5)** to see the redesigned lobby. Use the sidebar to travel to a station and open its menu. Character motion works on the existing native models. To display the new scenery meshes and small UI icons too, enable **Experience Settings → Security → Allow Mesh / Image APIs**; native scenery/text remain the fallback.
4. Step on green for Solo. Press **B / Build Mode**, place units/supplies, then **Start Run**. Use Q / LB for the build radial; slot 7 opens supplies. No XML or code needs to be pasted.

[Scenery + animation-source ZIP](https://github.com/yolozanarchy-spec/cool-rpg-/blob/pathforge-prototype/Pathforge/dist/Pathforge-Imported-Assets-v11.zip) · [Asset/animation setup](docs/ASSET-INTEGRATION.md) · [Complete source ZIP](https://github.com/yolozanarchy-spec/cool-rpg-/blob/pathforge-prototype/Pathforge/Pathforge-prototype.zip) · [Models/lobby reference renders](previews/README.md) · [Developer handoff](docs/HANDOFF.md)

**Verification:** 78 actual Luau sources compile and 141 named behavior tests pass, including a King-only defense simulation. A separate test executes the actual menu constructors against GUI doubles and checks 443 live button labels in an expanded fixture, separate menus, scroll/filter logic, bounded portraits, equip confirmation, prompts, entry previews and callbacks; its negative control reproduces the original missing-label defect. An additional test executes the actual route renderer against 3D property/vector doubles, checking all entrance trails, secondary edits, merged geometry, visibility/quality and bounded reused pools. Actual motion-sampler and ArtController checks cover original clip data, native model preservation, weapon attachment, 5× clip time and root/HP integrity. Mesh/image service doubles check shared caches and disabled-API fallback. Catalogue, XML and ZIP checks validate the delivered source/geometry. **Roblox Studio is unavailable here:** real platform interaction, UI/gamepad focus, multiplayer transport and DataStore integration remain unrun. Reference images are labeled Blender renders, not gameplay screenshots. See [testing](docs/TESTING.md) and [executed results](docs/validation.txt).

## V12 menus and lobby

Collection cards show real owned IDs, current mutations and actual equipped slots. The six-slot strip and equip dialog edit the current loadout; the reference’s six saved loadout presets and permanent collection levels are not introduced. Shrine rows retain the current mutation tradeoffs. Recruitment keeps ten equal 1/10 tower outcomes and adds a 75-coin chart purchase using the existing chart transaction. Header balances come from the real collection; no extra currency is invented.

The sidebar can travel only while free in the lobby. Travel destinations are server-selected points seven studs in front of the existing stations. Mutation/recruitment purchases still require the correct station and server proximity; match/queue collection locks remain. The center crystal, buildings, portal, stonework, banners, chest, warm lights, cliffs and waterfalls are native Parts and render without external uploads. Optional imported trees retain their native fallback. No Blender renders were regenerated for this update.

## Character motion and scenery

The original Brawler, Sniper, Engineer, Pyromancer, enemies and Royal troops retain their geometry and portraits. The pack supplies actual Idle, Walk, Run, Punch, SwordSlash, Shoot_OneHanded and PickUp motion, adapted to six rigid native body groups. Weapons/clothing move with their owner. Character motion needs no uploaded animation ID or Mesh API permission. Separate elbows/knees and death clips are not connected in this pass.

Seven scenery meshes replace tree/pine/rock/house props and village backdrops. Seven flat Kenney icons supplement readable text buttons. Those meshes/icons use optional local Mesh/Image APIs, with native fallback if unavailable. Core, portals, building supplies and mechanical tower models retain their existing designs. See the [source-derived model/pose previews](previews/README.md); these are Blender references, not Studio screenshots.

## Routes from every enemy portal

The route toggle now controls **all portal trails**, including a new portal during its twelve-second warning. Each entrance has a stable color, a marker above its portal pad and moving route motes. Shared segments draw once in a pale color; colored motes still show the individual routes toward the Core. Low quality retains all static trails while hiding animation.

Previews use the existing Walker estimate and shared server navigation fields. Building/removal and route-choice changes update every entrance. They are an estimate for that enemy profile; other profiles can make different fighting/detour choices. Dormant sockets have no trail until they begin forming. Siege retains its single entrance preview. The renderer reuses parts across updates/matches and caps moving motes at 80 with five entrances.

[Supplied packs and licenses](docs/ASSET-PACKS.md) records provenance. [Integration details](docs/ASSET-INTEGRATION.md) lists exact scenery mappings and explains the animation-only character adaptation.

## Build Mode and supplies

Matches begin in **Combat Mode** for movement and inspection. Press **B** or the **Build Mode** button before placing towers or supplies. **Q / LB** enters Build Mode and opens the radial; 1–6 selects units, and **7 / the Supplies radial option** opens building supplies. Exit Build Mode to clear the placement tool. The server validates this mode independently of the UI. Building during waves remains available and never pauses combat.

| Supply | Match-gold cost | Behavior / limit |
|---|---:|---|
| Wall | 25; first 25 reusable walls free | Blocks both armies; supports a protected half-range tower. 80 walls/gates combined. |
| Allied Gate | 60 | Royal troops pass; enemies route around. No tower mounting. Maximum 12 gates. |
| Spikes | 80 | Walkable trap: 10 damage per enemy every 0.8 game seconds, with normal once-only kill rewards. Maximum 12. |
| Teleporter | 120 per endpoint | Place two to link automatically. Royal troops use the pair as a route shortcut with a 3-game-second cooldown. Maximum eight endpoints. |
| Road | 15 | Walkable tile: Royal troops move 30% faster on it. Maximum 30. |

Structures cannot overlap terrain, portal/Core sites, another supply or active units. Walls/gates must preserve routes for current enemies, all future portals and allied troops. Teleporters are optional shortcuts; baseline connectivity is still required. Clicking a supply opens its description and removal control; removal requires Build Mode and refunds 70% of paid cost. Wall/tower selling and tower relocation retain their initial-setup restriction and also require Build Mode.

## Expanding enemy portals

Solo adds a random additional interior portal **after every five waves**: warning begins as waves 6, 11 and 16 launch. Before wave one, **Plan → Portal Every 5/10 Waves** selects the cadence. Each new portal has a visible **12-real-second warning**, including at 5× speed. Existing portals stay active, with a maximum of four extra portals.

Potential sites are reserved and validated during map creation, marked with small dormant sockets and shown in Plan. Players cannot build over them or seal their routes. Activated portals share the existing enemy budget in rotation; they do not duplicate the wave. Enemy wave IDs, actual-clear rewards, Auto Skip and final-straggler victory checks remain intact. King troops respond to nearby enemies or the nearest active portal. Siege retains its normal single-entry energy-send rules and does not expand portals.

## Light random terrain

Each lobby-launched match receives a server seed and one layout family:

- **Trees:** three or four small tree/rock groups.
- **Ruins:** three or four small ruin/rock groups.
- **River:** one river with two bridge crossings, without additional obstacle groups.

The logical grid is generated before the arena opens. Crystal/portal clearings are protected; obstacle attempts are bounded; every reserved entry must reach the Core. A failed layout falls back to a safe field. Terrain blocks troop routes and construction, while bridge cells stay walkable. Characters that fall into the river return to a valid spot near the Core. Physical river/bridge/avatar behavior still needs live Studio acceptance testing.

## Portrait-card hotbar

The six loadout slots now use larger model cards with hotkeys, role tags, mutation badges/labels, prices and a clear selected state. Match gold sits above the cards. The top HUD has a Core health bar, wave/enemy readout, timer and Start/Send Wave controls. A **Best** level label reflects the highest placed tower for that owned ID during the current match; it grants no levels to newly placed towers and is not permanent progression. Supplies occupy a separate Build Mode tray. No power rarity tiers were introduced from the reference image.

## The lobby hub

The central plaza has paved paths, standing signs and five small screen-edge interaction prompts. Large floating lobby labels were removed. Press **E / gamepad X** near a station, or tap its interaction hint. The side-screen **INVENTORY** button remains available anywhere.

| Area | Purpose |
|---|---|
| Battle Portal | Green pad: Solo Defense. Red/blue pads: Siege Duel. The nearby menu explains both modes; co-op remains planned. |
| Loadout Hall | Inspect owned units, search/filter/sort the scrolling grid, favorite/lock units and open the separate equip popup. |
| Mutation Shrine | Choose/replace, reroll, swap or clear mutations; buy talent charts. |
| Recruitment Workshop | Direct recruitment, random crates, obtained-unit preview and the full sixteen-tower catalogue. |
| How to Play board | Loadouts, mutations, recruitment and wave/duel instructions. |

This version uses **one active battlefield per server**, with one solo defender or **one attacker versus one defender**. Other players remain in the plaza and can use stations. A siege queue reserves the battlefield while its host configures the duel. Independent concurrent arenas, larger teams and cross-server matchmaking remain future work.

## Hosted siege rules

The first player stepping on red or blue gets exclusive setup authority. **No other player can join until that host confirms settings.** Both sides must then mark Ready. Loadouts cannot be edited while queued or playing.

The host chooses a defender budget ($2,000 / $3,000), preparation time (30 / 60 / 90 real seconds), and survival timer (120 / 180 / 240 game seconds). Settings become immutable for that match. If the host leaves an occupied queue, the remaining player becomes host and must reconfirm before joining reopens. An unattended setup expires after two minutes; an open queue expires after five.

Red begins with 60 energy, regenerates 5/second during combat, and can hold at most 120. Sending has a 0.6-second cooldown. Walker / Runner / Tank / Berserker / Healer cost 10 / 15 / 40 / 30 / 35 energy. No normal wave queue runs in siege. Blue wins by keeping the core alive until the timer expires; red wins by destroying it. Preparation starts combat automatically, and blue can start early once both players have entered the match.

Siege uses fixed **1×** speed for both players. Solo retains construction during combat and **1×–5×** speed, and now uses **Auto Skip** for overlapping waves. Leaving a live match forfeits it. Match results return everyone to the lobby after 45 seconds if they have not already returned.

## Continuous solo waves and Auto Skip

The first wave starts when you press **START RUN**. After that, the match stays in Combat until victory/defeat; clearing a wave immediately sends the next one. There is no between-wave preparation phase or Auto Play control. Building, upgrades, repair channels, buffs, friendly sentinels and station activities continue across intermediate wave clears.

**AUTO SKIP** is off by default. Enabling it sends the next wave **three game seconds after the current wave finishes spawning**, while any surviving enemies remain active. At 5× that delay takes 0.6 real seconds. Turning it off cancels the overlap countdown; normal continuous progression still works. You can also press **SEND WAVE** after spawning finishes to launch the next wave early yourself.

Every enemy retains its original wave ID. A wave pays match gold/Banker rewards and collection progress only when all its queued and living enemies are resolved, once per wave. Sending/skipping gives no early reward. Earlier waves can remain alive after later ones clear; final victory waits for every wave and remaining enemy. Enemy caps hold pending spawns instead of dropping them. Auto Skip is unavailable in siege and resets on a new run.

The lobby/workshop button helper now assigns its supplied text. Static actions, unit rows, mutation names, catalogue, Close, paging and purchase buttons no longer retain Roblox's default “Button” caption.

## Inventory, crates and talent charts

Press **INVENTORY** at the screen side or use the Loadout Hall. Owned units appear in a **scrollable four-column grid**, with no pages. Every card has a model, name, owned ID, compact mutation badge and equipped-slot marker. Hover for a short mutation name; selecting a card shows the full tradeoff. Duplicate Brawlers remain separate cards with independent mutations.

Search by tower, owned ID or mutation; combine All/Equipped/Favorites/Locked, tower-type and mutation filters. Sort by Newest, Oldest, Name or Mutation; Reset Filters clears the query. Levels belong to placed match towers and reset between runs, so inventory does not invent persistent unit levels or a highest-level collection ranking. The inventory supports 200 owned units while limiting grid ViewportFrames to **24** at once.

Selecting a card shows a larger **3D preview**, behavior description and every numeric **normal base stat**, including placement cost and zero/role-specific stats. These are labeled before mutation/upgrade/mount changes; mutation details are separate. King also shows all three troop stat sets.

Press **Equip**, choose Slot 1–6 in the smaller popup, then **Confirm**. The six-slot editor is no longer spread across the main inventory. **Favorite** is a saved display flag; **Lock Mutation** prevents applying/rerolling/swapping/clearing that specific unit's mutation until unlocked. Locked units can still be equipped. Unit selling remains a future option.

Inventory is viewable while queued or fighting, but editing and purchases are **view only** until returning to the lobby. Combat continues while inspecting. Opening a hub screen stops placement/repair input and cancels a station activity without reward. Recruitment and mutation transactions require the correct physical station, checked again by the server.

A new collection starts with the original five towers plus **two additional Sniper units**, 300 Forge Coins and three talent charts. Seven owned units fill six loadout slots, with one held in inventory. Each owned unit has its own ID and one optional mutation. The same kind can occupy several slots; the same unit ID cannot be duplicated across slots. Equipping an already equipped ID swaps the two slots.

Select an owned unit, press **Equip**, choose a slot and confirm. Match loadouts are copied on launch. Each placed tower retains independent match XP, stat points, milestone abilities and kill growth. Placing the same equipped unit again creates another independent tower instance; collection mutations are shared by that equipped card. Match tower progression still resets between runs.

| Collection action | Forge Coin cost |
|---|---|
| Random crate | 100 · each of the ten playable towers has equal **1/10** odds |
| Recruit a specific playable tower | 100 · guarantees the selected kind |
| Buy a talent chart | 75 |
| Choose/apply/replace a mutation | One talent chart |
| Random compatible reroll | One chart; excludes the current mutation |
| Swap mutations between two owned units | One chart; both results must be compatible |
| Clear a mutation back to Normal | Free; no chart refund |

There are no paid currency hooks. Duplicates remain usable units. The six planned towers **cannot drop or be purchased** before their mechanics are implemented. Inventory is capped at 200 units.

Clearing a solo wave earns **25 Forge Coins**, plus one chart every third cleared wave, once per wave. A completed eligible siege awards 100 coins to the winner, 40 to the other player and one chart each; it requires at least 60 combat seconds and 40 energy spent. Forfeits grant no siege completion payout. All rolls, spending, ownership, rewards and chosen mutations are server-owned.

## The eight mutations

At the Mutation Shrine, a chart lets you **choose** one compatible mutation. An explicitly labeled random reroll is optional. Replacing or swapping costs one chart, and mutations do not stack. Locked units are protected from all four mutation-changing actions; queued/playing accounts cannot edit.

| Mutation | Benefit | Drawback |
|---|---|---|
| Farsighted | +100% range | −50% damage |
| Heavy Hitter | +100% damage | −40% attack speed |
| Berserker | +75% attack speed | −50% health |
| Giant | +200% health | +50% placement cost |
| Prodigy | +100% contribution XP | −25% damage |
| Gambler | One extra milestone offer: up to four choices | +25% placement cost |
| Overcharged | +50% damage | −50% range |
| Efficient | −40% placement cost | −20% affected beneficial stats; slower summon intervals |

Damage/attack-speed tradeoffs also apply to Sentinel and Royal troop damage/attack speed. Mutations with damage drawbacks require a damaging tower; they are disabled for Banker/Engineer so a nonexistent drawback does not become a free benefit. Giant, Gambler and Efficient support those non-damage roles. Efficient scales beneficial damage/health/range/support stats, rounds relevant target counts and lengthens summon intervals. Mutation costs round up. Selling refunds the amount actually paid, preventing cheap-unit refund exploits. Wall mounting still halves the final upgraded range exactly.

## King and the Royal army

The new **King** is a separate tower; the existing Summoner keeps its local Sentinels. King costs **$750**, has **300 HP**, summons every **7 game seconds**, and normally supports **six living troops per placed King**. Troops cycle Guard → Swordsman → Archer and emerge from your current **Bastion Core/heart**, even when it was repositioned during setup.

| Troop | Base HP | Damage | Attacks/s | Range | Speed | Armour |
|---|---:|---:|---:|---:|---:|---:|
| Royal Guard | 200 | 9 | 0.75 | 3.2 studs | 7 studs/s | 3 |
| Royal Swordsman | 80 | 12 | 1.2 | 4 studs | 11 studs/s | 1 |
| Royal Archer | 48 | 8.4 | 1 | 20 studs | 10 studs/s | 0 |

Troops march toward the enemy entry, acquire enemies within **32 studs of themselves**, and fight when in their own attack range. Archers shoot at distance; melee troops advance. They follow cardinal routes around walls, can cross friendly tower cells and have visible health bars. Enemies retaliate against nearby troops, accounting for armour; dead troops free a summon slot. Damage, kills and contribution XP belong to the King that summoned them. Losing that King dismisses its troops.

The army continues through wave clears. Building cannot overlap a living marcher, wall off its next waypoint or trap its route. To bound work, the match allows at most **36 Royal troops**, each King has a hard cap of **12** after upgrades, and allied navigation shares cached routes with at most four new fields per simulation step. These are prototype limits, not a performance guarantee.

![King and Royal army — source-derived Blender render](previews/king-v7-army.png)

## The tower catalogue

The original five, batch 1's four additions and the **new King are playable now**: ten active towers in a sixteen-entry catalogue. Following the proposed staged rollout, batches 2 and 3 remain clearly labeled designs.

| Tower | Distinct role / mechanic | Status |
|---|---|---|
| Brawler | Melee frontline, oversized fists and health | Playable |
| Sniper | Long-range critical shots and penetration | Playable |
| Summoner | Creates friendly sentinels | Playable |
| Banker | Generates combat income | Playable |
| Engineer | Repairs nearby damaged towers | Playable |
| Pyromancer | Splash fire and lingering burns; repeated hits refresh a source | **New · batch 1** |
| Cryomancer | Chill stacks produce a short freeze, followed by freeze immunity | **New · batch 1** |
| Tesla | Lightning chains through distinct nearby enemies | **New · batch 1** |
| Artillery | Area shells with a minimum firing range | **New · batch 1** |
| King | Deploys Guard, Swordsman and Archer troops from the Core | **New · v7** |
| Guardian | Redirect nearby ground-tower damage into itself | Planned · batch 2 |
| Necromancer | Raise allies from nearby defeated enemies | Planned · batch 2 |
| Alchemist | Potion-based weakening/support | Planned · batch 2 |
| Trapper | Deploy bounded traps along nearby routes | Planned · batch 3 |
| Chronomancer | Local tower haste and occasional enemy rewind | Planned · batch 3 |
| Mimic | Copy a nearby base role while retaining independent progression | Planned · batch 3 |

All ten playable towers have original native part models, portraits, authoritative behavior and applicable milestone/raw-stat support. Artillery resolves damage immediately with cosmetic feedback; physical ballistic projectiles are future work. Stats/costs remain experimental, not a balance guarantee.

## Plain UI and specialist models

The menus use solid charcoal/gray surfaces, white text, a blue selected state and small native text badges. No gradients, ornate frames or image-pack dependencies are used. The combat hotbar uses the v9 portrait-card layout described above.

Click a tower or tap E / X to open its **right-side inspection panel** for level, mutation, HP, XP, upgrades, repair, sell and relocation. Its close control clears inspection. Sell/relocation retain their initial-setup restrictions. Proximity prompts use a small custom screen-edge hint, not Roblox's default black world popup; prompts are disabled during placement or other modals.

**Brawler, Sniper, Engineer and Pyromancer** are now native-part people: gauntleted fighter, hooded rifleman, wrench specialist and staff-wielding mage. Banker, Summoner, King, Tesla and Artillery keep their structure/machine identities. Original combat stats, footprints, wall protection and Brawler evolution are preserved.

![Specialist models — source-derived Blender render, not a Studio screenshot](previews/characters-v8.png)

## Previewed enemy entries

A match starts in preparation with one entry chosen from **four valid candidates**. The HUD identifies the current entry; Plan/minimap show the candidate pool and route. Before wave one, choose a candidate, roll another from the pool or manually select an allowed marked edge entry. Occupied, blocked, disconnected and too-close candidates are excluded.

The original entry locks when combat begins. Boundary/Core edits recompute valid initial choices; the separate expanding-portal system adds warned interior attack directions during solo combat.

## Preserved defense mechanics and controls

The 40×40 grid, 25 reusable free walls, customizable entry/core/boundary, intelligent enemy routing, ground vulnerability, protected half-range wall mounts, connecting castle walls, village stations, character/commander cameras, paid repairs, Rally and 20-wave solo sequence remain. Selling/relocation are available during initial setup, before START RUN. Combat construction rejects enemy overlap, blocked next waypoints and trapped routes before charging.

Towers offer up to three compatible choices from 24 milestone abilities at levels 10/20/30…; Gambler receives an additional offer. Raw stat points remain independent. Brawler's visual model evolves at levels 5/10/15/20. Other model-evolution families remain future work.

| Action | Keyboard / mouse | Gamepad |
|---|---|---|
| Walk / commander pan | WASD | Left stick |
| Camera / commander orbit | Mouse / Z,C | Right stick |
| Switch camera inside a match | Tab | Y |
| Sprint | Shift | Hold left-stick press |
| Toggle Build Mode / build menu | B / Q | LB enters Build Mode and opens radial |
| Select six loadout cards / wall | **1–6 / 7 supplies** | Radial menu |
| Place / select | Left click | RT / reticle |
| Rotate / cancel | R / Escape or right click | RB / B |
| Nearby station interaction | E | X |
| Manual repair / Rally | Hold T / F | Hold LT / D-pad up when unfocused |
| Mini-game strike | E / Space | A / X |
| Mini-game nodes | 1 / 2 / 3 / 4 | D-pad up / right / down / left |
| Focus lobby, inventory or match menus | Click | View / Select, then GUI navigation and A |

Rally/temporary combat effects scale with simulation time. Mini-game windows/cooldowns, avatar movement, repair-input renewal and lobby preparation countdown remain real-time. Auto Skip uses simulation time, so its three-second delay speeds up with combat. Intermediate wave clears preserve station sessions and summons; final victory settles only validated partial station progress. Cancellation, range loss, timeout and defeat pay nothing. Low/Medium/High art and bounded effects remain in the defender HUD.

## Collection saving and current limits

Cloud saving uses a server-owned DataStore with renewable session leases, 45-second saves and departure/shutdown saves. A published Roblox experience with working DataStore access is needed for persistence. If loading fails (common in an unpublished local file), the HUD explicitly says **Session only** and fallback starters are **never written over existing cloud data**. An account active elsewhere waits for its lock instead of opening a second editable saved session. Real DataStore operations remain unrun here; fake-backend lease tests do not replace engine testing.

- One battlefield and 1-v-1 siege only. Six tower designs remain planned. There is no cross-server matchmaking, ranked mode, larger teams or full attacker mini-game system.
- Studio loading, physical pads, gamepad/UI focus, real player movement, replication, saving and complete campaign/PvP balance need the [acceptance checklist](docs/TESTING.md).
- Native rigs use bounded procedural cosmetic posing, not skeletal animation. Royal troops use cached wall-aware routes; the original Summoner retains local nonblocking steering. Knockback is slow/stagger. Audio uses built-in cues with variations.
- Synthetic 1×/5× benchmarks exclude rendering, physics, UI, profile saves and network traffic. They do not establish device FPS or multiplayer capacity.

## Development and backups

An exact v10 backup was preserved as `/workspace/shared/Pathforge-before-assets-v11.zip`. Existing v2–v10 places and the archived v3 AI handoff remain available; `Pathforge.rbxlx` follows the current v11 build. The source ZIP includes current scripts, tests, builders, 25 native model templates (579 parts), renders and handoff documentation. Procedural supplies and terrain add runtime geometry beyond the 25 reusable templates.

```sh
python3 -m pip install -r tools/requirements.txt
python3 tools/verify.py --luau-bin /path/to/official/luau/tools
python3 tools/package.py --output-dir /your/download/folder
```

See [configuration](docs/CONFIGURATION.md), [handoff](docs/HANDOFF.md), and [testing](docs/TESTING.md) before extending the project.
