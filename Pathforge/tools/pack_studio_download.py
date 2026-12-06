"""A small ZIP download avoids browsers displaying the XML place as a web page."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
from hashlib import sha256
from lxml import etree
import shutil

ROOT=Path(__file__).resolve().parents[1]
place=ROOT/'dist/Pathforge-Terrain-v9.rbxlx'
archive=ROOT/'dist/Pathforge-Terrain-v9-Studio.zip'
assert place.exists(), 'Build the place first with tools/build_place.py'
instructions="""PATHFORGE — BUILD MODE, TERRAIN AND EXPANDING PORTALS v9

1. Extract this ZIP. In Roblox Studio choose File > Open from File and open
   Pathforge-Terrain-v9.rbxlx. Press Play (F5). No XML copying is required.
2. The plaza has separate Loadout, Mutation, Recruitment and Battle areas.
   E / gamepad X opens nearby stations. Green starts Solo; red/blue starts
   a hosted 1v1 siege. INVENTORY also opens from the side of the screen.
3. A new match starts in Combat Mode for movement/inspection. Press B or
   BUILD MODE before placing anything. Q / LB enters Build Mode with the
   radial. Keys 1-6 select units; 7 / Supplies opens building materials.
   Tab / Y switches commander view for distant placement. B exits building.
4. Supplies: Wall $25 (25 reusable free walls), Gate $60, Spikes $80,
   Teleporter $120 per endpoint, Road $15. Gates admit Royal troops and
   block enemies; they cannot support towers. Spikes damage enemies on
   the tile every .8 game seconds. Place two teleporters to link them;
   Royal troops use them with a 3-second cooldown. Roads speed Royals 30%.
   Select a supply to inspect/remove it in Build Mode. Limits/refunds and
   ownership are server validated. Keep every portal/Core route connected.
5. Solo: build then START RUN once. Waves continue without pauses. AUTO SKIP
   overlaps the next wave three game seconds after spawning ends. SEND WAVE
   does it manually. Solo speed is 1x-5x. Combat construction is allowed in
   Build Mode; tower/wall selling and relocation remain initial setup only.
6. Additional random interior enemy portals form after every five waves
   by default (waves 6, 11, 16 begin the warnings). Before starting, Plan
   can change the cadence to ten. Each gets 12 REAL seconds of warning,
   even at 5x. Up to four extras share the existing wave's enemy budget;
   survivors and rewards retain their original wave IDs. Siege does not
   expand portals and remains fixed at 1x with energy-based enemy sends.
7. Terrain receives a new server seed each match. It adds only three or
   four tree/rock/ruin groups, or one river with two bridge crossings.
   Protected Core/portal clearings and route validation happen before the
   arena opens; invalid generation falls back safely. Terrain cannot be
   built through. Falling into the river returns your avatar near the Core.
8. The hotbar has six portrait cards, mutation/role/price/hotkey/selection,
   match gold above, and a top Core HP bar/wave timer. Best is the highest
   placed level for that owned ID this match, not a permanent unit level.
9. Inventory scrolls with search/filter/sort/favorites/locks. Equip opens a
   separate six-slot confirmation. Duplicate kinds keep separate owned IDs.
   Mutation management and charts belong at the Shrine; recruiting/crates
   belong at Recruitment. Match/queue inventory is view only.
10. King sends Guard, Swordsman and Archer troops from the Core. All ten
    playable towers retain independent match progression and chosen
    mutations. Crates cost 100 Forge Coins with equal 1/10 odds; direct
    recruit costs 100 and a talent chart 75. Six designs remain planned.

Cloud collection saving needs a published experience with DataStore access.
Failed loading is explicitly session-only and never overwrites saved data.
Native XML/source/geometry/ZIP and automated behavior checks passed; live
Studio UI, gamepad, physics, multiplayer and DataStore tests remain unrun
in this Linux build environment. Source, executed checks and acceptance:
https://github.com/yolozanarchy-spec/cool-rpg-/tree/pathforge-prototype/Pathforge
"""
with ZipFile(archive,'w',ZIP_DEFLATED) as z:
    z.write(place,place.name)
    z.writestr('OPEN-IN-ROBLOX-STUDIO.txt',instructions)
with ZipFile(archive) as z:
    assert z.testzip() is None
    assert set(z.namelist())=={'Pathforge-Terrain-v9.rbxlx','OPEN-IN-ROBLOX-STUDIO.txt'}
    content=z.read(place.name)
    assert sha256(content).digest()==sha256(place.read_bytes()).digest()
    assert sorted(n.text for n in etree.fromstring(content).findall('.//ProtectedString')) == sorted(p.read_text() for p in (ROOT/'src').rglob('*.lua'))
output=Path('/workspace/shared')
if output.is_dir():shutil.copy2(archive,output/archive.name)
print(f'PASS: {archive}: {archive.stat().st_size:,} bytes; verified place at ZIP root, CRCs and source hash')
