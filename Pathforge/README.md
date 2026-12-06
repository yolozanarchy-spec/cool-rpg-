# Pathforge — inventory and Royal army v7

Build a maze, collect distinct tower units, choose mutations and defend your core. This update adds an always-accessible Inventory button, a grid of separately owned units, full base-stat descriptions and 3D previews. The new King tower deploys an army from your Core. Continuous waves, overlapping Auto Skip, the three-platform lobby, red/blue siege duel, six slots and eight chosen mutations remain.

**[Get the Roblox Studio ZIP on GitHub](https://github.com/yolozanarchy-spec/cool-rpg-/blob/pathforge-prototype/Pathforge/dist/Pathforge-Inventory-v7-Studio.zip)** → click **Download raw file ↓** or **View raw**.

1. Extract the ZIP.
2. In **Roblox Studio → File → Open from File**, open **Pathforge-Inventory-v7.rbxlx**.
3. Inspect the native model gallery, then press **Play (F5)** to enter the lobby.
4. Walk onto one of the three platforms. No XML or code needs to be pasted.

[Complete source ZIP](https://github.com/yolozanarchy-spec/cool-rpg-/blob/pathforge-prototype/Pathforge/Pathforge-prototype.zip) · [Models/lobby reference renders](previews/README.md) · [Developer handoff](docs/HANDOFF.md)

**Verification:** 51 actual Luau sources compile and 89 named behavior tests pass, including a King-only defense simulation. A separate test executes the actual menu constructors against GUI doubles and checks 91 live button labels, inventory cards, details, read-only match controls and callbacks; its negative control reproduces the original missing-label defect. Catalogue, XML and ZIP checks validate the delivered source/geometry. **Roblox Studio is unavailable here:** real platform interaction, UI/gamepad focus, multiplayer transport and DataStore integration remain unrun. Reference images are labeled Blender renders, not gameplay screenshots. See [testing](docs/TESTING.md) and [executed results](docs/validation.txt).

## The three platforms

| Platform | What happens |
|---|---|
| 1 · Green · Solo defense | Starts your own run against the existing normal waves, using your frozen six-slot loadout. Build first, then press START RUN once; all later waves continue without preparation breaks. |
| 2 · Split red/blue · Siege duel | Red sends enemies using attack energy; blue builds and holds the core. The first arrival on **either side** hosts the settings. |
| 3 · Purple · Collection workshop | Inspect owned units, change loadout, recruit/open crates, spend talent charts and view the full tower roadmap. |

This version uses **one active battlefield per server**, with one solo defender or **one attacker versus one defender**. Other players remain in the lobby and can use the workshop. A siege queue reserves the battlefield while its host configures the duel; it cannot be overwritten by a solo run. Independent concurrent arenas, larger teams and cross-server matchmaking are future work.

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

Press **INVENTORY** at the side of the screen in the lobby or during either match role. Owned units appear in a four-column grid, twelve per page. Every card shows its tower, mutation, unit ID, equipped slot and a miniature model. Two Brawlers remain two separate cards; applying Giant to one leaves the other Normal. There are no power grades or rarities.

Selecting a card shows a larger **3D preview**, a description of its actual behavior and every numeric **normal base stat**, including placement cost and role-specific stats. Base values are labeled before mutations, upgrades and mounting; the selected unit's mutation is listed separately. The King also shows all three troop stat sets. Use the MUTATIONS tab to spend a chart on that specific unit.

Inventory can be inspected while queued or fighting, but loadout, mutation and purchase controls are **view only** until you return to the lobby. Combat continues while the window is open. Opening it stops placement/repair input and closes an active station activity without a reward. Platform three still opens the same inventory.

A new collection starts with the original five towers plus **two additional Sniper units**, 300 Forge Coins and three talent charts. Seven owned units fill six loadout slots, with one held in inventory. Each owned unit has its own ID and one optional mutation. The same kind can occupy several slots; the same unit ID cannot be duplicated across slots. Equipping an already equipped ID swaps the two slots.

Choose a slot, select an owned unit, then use **Equip**. Match loadouts are copied on launch. Each placed tower retains independent match XP, stat points, milestone abilities and kill growth. Placing the same equipped unit again creates another independent tower instance; collection mutations are shared by that equipped card. Match tower progression still resets between runs.

| Collection action | Forge Coin cost |
|---|---|
| Random crate | 100 · each of the ten playable towers has equal **1/10** odds |
| Recruit a specific playable tower | 100 · guarantees the selected kind |
| Buy a talent chart | 75 |
| Apply/replace a mutation | One talent chart |

There are no paid currency hooks. Duplicates remain usable units. The six planned towers **cannot drop or be purchased** before their mechanics are implemented. Inventory is capped at 200 units.

Clearing a solo wave earns **25 Forge Coins**, plus one chart every third cleared wave, once per wave. A completed eligible siege awards 100 coins to the winner, 40 to the other player and one chart each; it requires at least 60 combat seconds and 40 energy spent. Forfeits grant no siege completion payout. All rolls, spending, ownership, rewards and chosen mutations are server-owned.

## The eight mutations

A chart lets you **choose**, rather than randomly roll, one compatible mutation. Replacing it consumes another chart; mutations do not stack on one unit.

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

## Preserved defense mechanics and controls

The 40×40 grid, 25 reusable free walls, customizable entry/core/boundary, intelligent enemy routing, ground vulnerability, protected half-range wall mounts, connecting castle walls, village stations, character/commander cameras, paid repairs, Rally and 20-wave solo sequence remain. Selling/relocation are available during initial setup, before START RUN. Combat construction rejects enemy overlap, blocked next waypoints and trapped routes before charging.

Towers offer up to three compatible choices from 24 milestone abilities at levels 10/20/30…; Gambler receives an additional offer. Raw stat points remain independent. Brawler's visual model evolves at levels 5/10/15/20. Other model-evolution families remain future work.

| Action | Keyboard / mouse | Gamepad |
|---|---|---|
| Walk / commander pan | WASD | Left stick |
| Camera / commander orbit | Mouse / Z,C | Right stick |
| Switch camera inside a match | Tab | Y |
| Sprint | Shift | Hold left-stick press |
| Build menu | Q | LB |
| Select six loadout cards / wall | **1–6 / 7** | Radial menu |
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

An exact v6 backup was preserved as `/workspace/shared/Pathforge-before-inventory-v7.zip`. Existing v2–v6 places and the archived v3 AI handoff remain available; `Pathforge.rbxlx` follows the current v7 build. The source ZIP includes current scripts, tests, builders, 25 native model templates (599 parts), renders and handoff documentation.

```sh
python3 -m pip install -r tools/requirements.txt
python3 tools/verify.py --luau-bin /path/to/official/luau/tools
python3 tools/package.py --output-dir /your/download/folder
```

See [configuration](docs/CONFIGURATION.md), [handoff](docs/HANDOFF.md), and [testing](docs/TESTING.md) before extending the project.
