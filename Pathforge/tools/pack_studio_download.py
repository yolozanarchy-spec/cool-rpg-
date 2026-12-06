"""A small ZIP download avoids browsers displaying the XML place as a web page."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
from hashlib import sha256
from lxml import etree
import shutil

ROOT=Path(__file__).resolve().parents[1]
place=ROOT/'dist/Pathforge-Continuous-v6.rbxlx'
archive=ROOT/'dist/Pathforge-Continuous-v6-Studio.zip'
assert place.exists(), 'Build the place first with tools/build_place.py'
instructions='PATHFORGE — CONTINUOUS WAVES / BUTTON FIX v6\n\n1. Extract this ZIP.\n2. In Roblox Studio choose File > Open from File > Pathforge-Continuous-v6.rbxlx.\n3. Press Play (F5) to enter the three-platform lobby. Labels now show each action.\n4. Green starts solo, red/blue queues a siege, purple opens the collection workshop.\n5. Solo: build your initial maze and press START RUN once. All later waves continue\n   automatically when enemies are cleared. There are no preparation breaks.\n6. AUTO SKIP replaces Auto Play. When ON, the next wave is sent 3 game seconds\n   after the current wave finishes spawning, even with enemies still alive.\n   SEND WAVE also sends the next wave manually once spawning has finished.\n   Skipping preserves enemies and grants no rewards until that wave is cleared.\n7. Build and upgrade during combat. Selling and relocation are initial-setup actions.\n   Speed remains 1x-5x in solo. The first wave never starts from toggling AUTO SKIP.\n8. Siege remains 1v1, with host settings and fixed 1x. It has no Auto Skip option.\n9. Use Return to Lobby after the result; leaving a live match forfeits it.\n\nInventory: six slots, duplicate unit IDs, eight chosen mutations via talent charts,\nand nine playable towers. Six later catalogue designs remain planned and cannot drop.\nCollection saving requires a published experience with working DataStore access.\nLocal loading failure is explicitly session-only and never overwrites saved starters.\n\nThe .rbxlx opens in Roblox Studio, not a browser. No XML copying is required.\nStudio rendering/controller/multiplayer/DataStore integration remains unrun here.\nSource and verification:\nhttps://github.com/yolozanarchy-spec/cool-rpg-/tree/pathforge-prototype/Pathforge\n'
with ZipFile(archive,'w',ZIP_DEFLATED) as z:
    z.write(place,place.name)
    z.writestr('OPEN-IN-ROBLOX-STUDIO.txt',instructions)
with ZipFile(archive) as z:
    assert z.testzip() is None
    assert set(z.namelist())=={'Pathforge-Continuous-v6.rbxlx','OPEN-IN-ROBLOX-STUDIO.txt'}
    content=z.read(place.name)
    assert sha256(content).digest()==sha256(place.read_bytes()).digest()
    assert sorted(n.text for n in etree.fromstring(content).findall('.//ProtectedString')) == sorted(p.read_text() for p in (ROOT/'src').rglob('*.lua'))
output=Path('/workspace/shared')
if output.is_dir():shutil.copy2(archive,output/archive.name)
print(f'PASS: {archive}: {archive.stat().st_size:,} bytes; verified place at ZIP root, CRCs and source hash')
