"""A small ZIP download avoids browsers displaying the XML place as a web page."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
from hashlib import sha256
from lxml import etree
import shutil

ROOT=Path(__file__).resolve().parents[1]
place=ROOT/'dist/Pathforge-3D-v2.rbxlx'
archive=ROOT/'dist/Pathforge-3D-v2-Studio.zip'
assert place.exists(), 'Build the place first with tools/build_place.py'
instructions='''PATHFORGE — ROBLOX STUDIO DOWNLOAD

1. Extract this ZIP (Windows: right-click > Extract All; Mac: double-click).
2. Open Roblox Studio.
3. Choose File > Open from File and select Pathforge-3D-v2.rbxlx.
4. The 3D model gallery appears. Press Play (F5) to start the game.

The .rbxlx file is the game. Open it in Roblox Studio, not in a web browser.
No code needs to be copied or pasted.

The game contains upgraded 3D towers, enemies, walls, core and a visible
model showcase. Script, simulation and model export checks passed;
Roblox Studio playtesting remains unverified.
'''
with ZipFile(archive,'w',ZIP_DEFLATED) as z:
    z.write(place,place.name)
    z.writestr('OPEN-IN-ROBLOX-STUDIO.txt',instructions)
with ZipFile(archive) as z:
    assert z.testzip() is None
    assert set(z.namelist())=={'Pathforge-3D-v2.rbxlx','OPEN-IN-ROBLOX-STUDIO.txt'}
    content=z.read(place.name)
    assert sha256(content).digest()==sha256(place.read_bytes()).digest()
    assert len(etree.fromstring(content).findall('.//ProtectedString'))==28
output=Path('/workspace/shared')
if output.is_dir():shutil.copy2(archive,output/archive.name)
print(f'PASS: {archive}: {archive.stat().st_size:,} bytes; verified place at ZIP root, CRCs and source hash')
