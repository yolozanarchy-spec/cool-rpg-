"""A small ZIP download avoids browsers displaying the XML place as a web page."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
from hashlib import sha256
from lxml import etree
import shutil

ROOT=Path(__file__).resolve().parents[1]
place=ROOT/'dist/Pathforge-Lobby-v5.rbxlx'
archive=ROOT/'dist/Pathforge-Lobby-v5-Studio.zip'
assert place.exists(), 'Build the place first with tools/build_place.py'
instructions='PATHFORGE — LOBBY / COLLECTION UPDATE v5\n\n1. Extract this ZIP.\n2. In Roblox Studio choose File > Open from File > Pathforge-Lobby-v5.rbxlx.\n3. Inspect the model gallery, then press Play (F5) to enter the lobby.\n4. Platform 1 (green): solo normal waves. Platform 2: red attacker / blue defender.\n   First arrival sets rules; joining stays locked until confirmation. Both ready up.\n5. Platform 3 (purple): six-slot loadout, owned units, crates and talent charts.\n   Duplicate units have separate IDs. A chart chooses one mutation for one unit.\n6. Match controls: WASD walks, Tab / Y switches camera, Q / LB opens build menu.\n   Keys 1-6 choose loadout slots, 7 selects walls. Defender can build during waves.\n7. Attacker sends enemies using the red energy panel. Blue holds the core timer.\n8. Use Return to Lobby after a result. Leaving early forfeits the run.\n\nCrates contain 9 PLAYABLE towers, with equal 1/9 odds and no power rarities.\nThe remaining 6 designs in the 15-tower catalogue are marked planned and cannot drop.\nForge Coins are earned by playing. Direct recruitment avoids random rolls.\n\nThis prototype uses ONE active battlefield per server, including 1-v-1 siege.\nCloud collection saving requires a published Roblox experience with DataStore access.\nIf cloud loading fails, the HUD explicitly marks the inventory session-only and\nwill never overwrite existing cloud data with temporary starter items.\n\nThe .rbxlx file opens in Roblox Studio, not a browser. Do not copy/paste XML.\nActual Studio/controller/multiplayer/DataStore integration testing remains unrun here.\nSource, detailed controls, validation and known limits:\nhttps://github.com/yolozanarchy-spec/cool-rpg-/tree/pathforge-prototype/Pathforge\n'
with ZipFile(archive,'w',ZIP_DEFLATED) as z:
    z.write(place,place.name)
    z.writestr('OPEN-IN-ROBLOX-STUDIO.txt',instructions)
with ZipFile(archive) as z:
    assert z.testzip() is None
    assert set(z.namelist())=={'Pathforge-Lobby-v5.rbxlx','OPEN-IN-ROBLOX-STUDIO.txt'}
    content=z.read(place.name)
    assert sha256(content).digest()==sha256(place.read_bytes()).digest()
    assert sorted(n.text for n in etree.fromstring(content).findall('.//ProtectedString')) == sorted(p.read_text() for p in (ROOT/'src').rglob('*.lua'))
output=Path('/workspace/shared')
if output.is_dir():shutil.copy2(archive,output/archive.name)
print(f'PASS: {archive}: {archive.stat().st_size:,} bytes; verified place at ZIP root, CRCs and source hash')
