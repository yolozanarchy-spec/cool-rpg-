"""A small ZIP download avoids browsers displaying the XML place as a web page."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
from hashlib import sha256
from lxml import etree
import shutil

ROOT=Path(__file__).resolve().parents[1]
place=ROOT/'dist/Pathforge-Polish-v4.rbxlx'
archive=ROOT/'dist/Pathforge-Polish-v4-Studio.zip'
assert place.exists(), 'Build the place first with tools/build_place.py'
instructions='''PATHFORGE — ROBLOX STUDIO DOWNLOAD

1. Extract this ZIP (Windows: right-click > Extract All; Mac: double-click).
2. Open Roblox Studio.
3. Choose File > Open from File and select Pathforge-Polish-v4.rbxlx.
4. The 3D model gallery appears. Press Play (F5) to start the game.
5. WASD walks; Tab switches character/commander mode. On gamepad use Y.
6. Q / LB opens the build menu. Start Wave when your defenses are ready.
7. Use Auto / Speed above the hotbar for later waves and 1x-5x combat speed.
   Select a level-10 tower to choose a milestone ability. You can build during waves.
8. During a wave: T / LT holds paid repair nearby, F / D-pad Up uses Rally.
   Approach a station and use E / X to interact.

The .rbxlx file is the game. Open it in Roblox Studio, not in a web browser.
No code needs to be copied or pasted.

This polish update contains improved native models/scenery, connecting castle
walls, 24 milestone abilities, auto-start, active building and 1x-5x combat speed. Full source, controls and limitations:
https://github.com/yolozanarchy-spec/cool-rpg-/tree/pathforge-prototype/Pathforge
Roblox Studio playtesting remains unverified in the Linux build environment.
'''
with ZipFile(archive,'w',ZIP_DEFLATED) as z:
    z.write(place,place.name)
    z.writestr('OPEN-IN-ROBLOX-STUDIO.txt',instructions)
with ZipFile(archive) as z:
    assert z.testzip() is None
    assert set(z.namelist())=={'Pathforge-Polish-v4.rbxlx','OPEN-IN-ROBLOX-STUDIO.txt'}
    content=z.read(place.name)
    assert sha256(content).digest()==sha256(place.read_bytes()).digest()
    assert sorted(n.text for n in etree.fromstring(content).findall('.//ProtectedString')) == sorted(p.read_text() for p in (ROOT/'src').rglob('*.lua'))
output=Path('/workspace/shared')
if output.is_dir():shutil.copy2(archive,output/archive.name)
print(f'PASS: {archive}: {archive.stat().st_size:,} bytes; verified place at ZIP root, CRCs and source hash')
