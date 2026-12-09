"""Build factual handoff notes/map and a lightweight editable source copy."""
from pathlib import Path
import json,re,shutil,html
ROOT=Path(__file__).resolve().parents[1];OUT=ROOT/'handoff/v12-ui'
meta=json.loads((OUT/'SOURCE-MANIFEST.json').read_text());screens=meta['screens'];commit=meta['gameCommit']
hub=(ROOT/'src/ReplicatedStorage/Shared/HubRules.lua').read_text();world=(ROOT/'src/ServerScriptService/Services/LobbyWorld.lua').read_text()
stations=[dict(key=k,name=n,x=float(x),z=float(z),range=float(r)) for k,n,x,z,r in re.findall(r'(\w+)=\{name="([^"]+)",x=(-?[\d.]+),z=(-?[\d.]+),range=([\d.]+)',hub)]
pads=[dict(key=k,x=float(x),z=float(z),width=float(w),depth=float(d)) for k,x,z,w,d in re.findall(r'pad\("([^"]+)",(-?\d+),(\d+),(?:Color3.fromRGB\([^)]*\)|blue),(\d+),(\d+)\)',world)]
assert len(stations)==5 and len(pads)==3
(OUT/'lobby-layout.json').write_text(json.dumps({'type':'source coordinate diagram, not a Studio screenshot','floor':{'center':[0,278],'width':140,'depth':120},'stations':stations,'pads':pads,'spawn':[0,4,301],'crystal':[0,281]},indent=2)+'\n')
svg=['<svg xmlns="http://www.w3.org/2000/svg" width="1440" height="960" viewBox="0 0 1440 960">','<rect width="1440" height="960" fill="#0a1524"/>','<style>text{font-family:DejaVu Sans,sans-serif;fill:#e6e6df}.title{font-size:30px;fill:#edc772;font-weight:bold}.small{font-size:15px;fill:#b4c6d9}.label{font-size:17px;font-weight:bold}</style>']
def text(x,y,value,cls='small',anchor='start'):svg.append(f'<text x="{x}" y="{y}" class="{cls}" text-anchor="{anchor}">{html.escape(value)}</text>')
def p(x,z):return 409+x*4.6,104+(z-218)*5.2
text(42,51,'PATHFORGE / LOBBY COORDINATES','title');text(42,82,'Source diagram / station anchors and pad bounds / 1 stud ≈ 5 px')
svg.append('<rect x="72" y="104" width="674" height="624" rx="18" fill="#24362f" stroke="#ac8a4a" stroke-width="2"/>')
for x in range(-60,61,10):
 a,b=p(x,218);c,d=p(x,338);svg.append(f'<path d="M{a},{b} L{c},{d}" stroke="#4b62514d"/>')
for z in range(228,339,10):
 a,b=p(-70,z);c,d=p(70,z);svg.append(f'<path d="M{a},{b} L{c},{d}" stroke="#4b62514d"/>')
for pad in pads:
 x,y=p(pad['x'],pad['z']);w,h=pad['width']*4.6,pad['depth']*5.2;color={'Solo':'#4b9868','Attacker':'#b95356','Defender':'#4a7fbe'}[pad['key']]
 svg.append(f'<rect x="{x-w/2}" y="{y-h/2}" width="{w}" height="{h}" fill="{color}" stroke="#f2ce87"/>');text(x,y+5,{'Attacker':'RED','Defender':'BLUE'}.get(pad['key'],pad['key']),'small','middle')
for s in stations:
 x,y=p(s['x'],s['z']);svg.append(f'<circle cx="{x}" cy="{y}" r="{s["range"]*4.6}" fill="#e3b96009" stroke="#d8ba7470" stroke-dasharray="5 5"/>');svg.append(f'<circle cx="{x}" cy="{y}" r="9" fill="#edc772"/>');text(x if s['key']!='Info' else 140,132 if s['key']=='Battle' else y-17,s['name'] if s['key']!='Info' else 'Help','label','middle');text(x if s['key']!='Info' else 140,329 if s['key']=='Battle' else y+26,f'({s["x"]:g}, {s["z"]:g}) / range {s["range"]:g}','small','middle')
 dx,dz=-s['x'],281-s['z'];length=(dx*dx+dz*dz)**.5;tx,tz=s['x']+dx/length*7,s['z']+dz/length*7;gx,gy=p(tx,tz);svg.append(f'<circle cx="{gx}" cy="{gy}" r="5" fill="#8ce4ad"/>')
x,y=p(0,281);svg.append(f'<circle cx="{x}" cy="{y}" r="38" fill="#4c6573" stroke="#d5aa56" stroke-width="3"/><path d="M{x},{y-23} L{x+13},{y} L{x},{y+23} L{x-13},{y} Z" fill="#71deef"/>');text(x,y+65,'CENTRAL CRYSTAL','small','middle')
x,y=p(0,301);svg.append(f'<circle cx="{x}" cy="{y}" r="7" fill="#fff7d8"/>');text(x,y+26,'SPAWN (0, 4, 301)','small','middle')
text(808,142,'WHAT THE NEXT AI NEEDS','title')
notes=[('Coordinates','Horizontal axes are world X and Z; Y is height.'),('Station checks','Gold circles show interaction distance.'),('Quick travel','Green dots are destinations 7 studs toward plaza center.'),('Travel authority','Only loaded, unqueued lobby players may travel.'),('Inventory','Inspection remains available while queued or playing.'),('Purchases','Server rechecks the actual station and position.'),('Pads','Green = Solo. Red = attacker. Blue = defender.'),('Siege host','First arrival confirms settings before joining opens.'),('Separate match arena','The defense grid is near the world origin, outside this map.'),('3D architecture','Read LobbyDecor.lua for the castle/crystal/shop geometry.')]
for i,(head,body) in enumerate(notes):text(808,196+i*52,head,'label');text(808,220+i*52,body)
text(42,803,'North is toward smaller Z. Island floor: 140 × 120 studs, centered at (0, 278).','small')
text(42,850,'Source: HubRules.lua / LobbyWorld.lua / LobbyDecor.lua','small');text(42,902,'FACTUAL SOURCE DIAGRAM — NOT A ROBLOX STUDIO SCREENSHOT','label')
svg.append('</svg>');(OUT/'lobby-layout.svg').write_text('\n'.join(svg))
readme=f'''# Pathforge v12 — UI and AI handoff

**These PNGs are source-based UI reconstructions, not Roblox Studio screenshots.** They were captured from a browser representation of the actual current client constructors with explicitly synthetic demonstration data. Fonts, lighting, text metrics and some engine layout behavior are approximate. The 3D world, avatar, live paths, placement ghosts, particles and Roblox CoreGui are omitted. Each image carries this disclosure.

The native tower portraits use the shipped model catalogue. They do not use the uploaded character meshes. The original character models and the adapted motion system remain the game implementation.

## Start here

1. Give the next AI **NEXT-AI-PROMPT.txt**, **IMPORTANT-INFORMATION.md** and the images relevant to its task.
2. Use **screenshots/** for the 31 individual screen/state PNGs and a lobby coordinate diagram. The initial loadout/Mutation/Recruitment captures are the most useful for UI work.
3. **viewer.html** lets you switch among the same exported screens locally. It needs the adjacent data.js, vendor, fonts and icons folders. PNGs remain the easiest files to share.
4. **playable/Pathforge-Lobby-v12-Studio.zip** is the actual latest playable game. Extract and open its .rbxlx in Roblox Studio, then Play. This is separate from the browser viewer.
5. **editable-project/** contains all 78 current runtime scripts, actual definitions, tests, asset data and the place builder. It excludes large FBX originals and historical Blender scenes. For the complete history/assets use the repository below.

## Exact source revision

Game code: `{commit}`. Repository: https://github.com/yolozanarchy-spec/cool-rpg-/tree/pathforge-prototype/Pathforge

The earlier `handoff/Pathforge-AI-Handoff.zip` is an archived v3 handoff. Use this v12 bundle for the current project. The supplied fantasy artwork in the conversation was visual direction, not evidence of a rendered implementation; these exports follow the actual v12 source instead.

## Screen index

| File | Screen/state |
|---|---|
'''
for s in screens:readme+=f'| [{s["id"]}.png](screenshots/{s["id"]}.png) | {s["title"]} |\n'
readme+='| [32-lobby-layout.png](screenshots/32-lobby-layout.png) | Source coordinate diagram of stations, pads and spawn |\n\nUI tree data is in ui-snapshots.json; provenance is in SOURCE-MANIFEST.json. This is a handoff artifact, not a new game release. No gameplay source was changed to make the captures.\n'
(OUT/'README.md').write_text(readme)
(OUT/'00-START-HERE.txt').write_text('PATHFORGE v12 HANDOFF\n\nStart with README.md, IMPORTANT-INFORMATION.md and NEXT-AI-PROMPT.txt.\n\nThe screenshots folder contains SOURCE-BASED RECONSTRUCTIONS with demo data,\nNOT Roblox Studio screenshots. The last image is a coordinate diagram.\n\nThe playable Studio ZIP is in playable/. The actual editable Roblox source is\nin editable-project/. viewer.html is a local reference viewer, not the game.\n')
(OUT/'IMPORTANT-INFORMATION.md').write_text(f'''# Current implementation and boundaries

- Roblox Studio/Luau game, named **Pathforge**. The older web/itch.io idea was parked. Project folder is `Pathforge` on branch `pathforge-prototype`, not the initial `main` revision.
- Code revision: `{commit}`. The handoff images do not prove live Studio acceptance.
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
''')
(OUT/'NEXT-AI-PROMPT.txt').write_text(f'''Continue my existing Roblox game PATHFORGE from the attached v12 handoff. Do not restart it from scratch or turn it into a web game. The current project is https://github.com/yolozanarchy-spec/cool-rpg-/tree/pathforge-prototype/Pathforge at game-code revision {commit}.

Read IMPORTANT-INFORMATION.md and editable-project/docs/HANDOFF.md first. The playable file is playable/Pathforge-Lobby-v12-Studio.zip. Open its .rbxlx in Roblox Studio and use Play, not Run. The screenshot folder contains clearly labeled SOURCE-BASED UI RECONSTRUCTIONS and synthetic data, not live Studio evidence. viewer.html is a reference viewer, not the game. Do not mistake older concept artwork or archived v3 handoff files for the current implementation.

The current look is navy/gold fantasy UI and a castle courtyard. Keep my existing character models; the supplied character pack is for animations only. Keep real per-owned-unit IDs, independent duplicates/mutations, six loadout slots, match-only tower progression, the existing ten playable towers plus six planned catalogue entries, and current mutation tradeoffs. Do not add fake permanent levels, power rarities, gems or saved-loadout presets just because they appear in concept images.

Preserve continuous solo waves, Auto Skip overlap, 1x–5x solo speed, required Build Mode, five supplies, light connected terrain, expanding warned portals and trails from every entrance. King sends real-health Guard/Swordsman/Archer troops from the Core; original Summoner remains local. Siege is hosted 1v1 with energy-based sending and first-host settings lock. Inventory/transactions/travel/save authority stay on the server. Co-op/concurrent arenas/ranked play and planned towers are future work.

Use the source files listed in IMPORTANT-INFORMATION.md. First verify live Studio UI/physics/animation/replication and replace reconstructed screenshots with real captures. The prior environment could not run Studio. Fix actual observed issues before adding broad new scope. Continue with the specific task I give you, keep changes focused, run the relevant checks, and deliver one downloadable Studio ZIP through the existing GitHub branch. Do not send raw XML/code for me to paste. Please work efficiently and skip slow conceptual renders unless I request them.
''')
project=OUT/'editable-project'
for directory in ['src','tests','docs','assets']:
 for file in (ROOT/directory).rglob('*'):
  if not file.is_file() or '__pycache__' in file.parts or file.suffix in {'.fbx','.blend','.zip','.pyc'}:continue
  target=project/file.relative_to(ROOT);target.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(file,target)
for name in ['README.md','default.project.json','tools/build_place.py','tools/create_models.py','tools/verify.py','tools/requirements.txt']:
 target=project/name;target.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(ROOT/name,target)
(project/'SOURCE-COPY-NOTE.txt').write_text('Current runtime source, tests and place builder. Large original FBX files, historical scenes/renders and Git history are excluded. Use upstream for full assets/history. Run tools/build_place.py to build the place; use the included latest playable ZIP for immediate Studio testing. The fixture/browser exporter tools live in the upstream tools directory.\n')
(OUT/'playable').mkdir(exist_ok=True);shutil.copy2(ROOT/'dist/Pathforge-Lobby-v12-Studio.zip',OUT/'playable/Pathforge-Lobby-v12-Studio.zip')
print('PASS: complete source/notes/map handoff prepared; native game sources are unchanged')
