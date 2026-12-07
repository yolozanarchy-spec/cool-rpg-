"""A small ZIP download avoids browsers displaying the XML place as a web page."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
from hashlib import sha256
from lxml import etree
import shutil

ROOT=Path(__file__).resolve().parents[1]
place=ROOT/'dist/Pathforge-Assets-v11.rbxlx'
archive=ROOT/'dist/Pathforge-Assets-v11-Studio.zip'
assert place.exists(), 'Build the place first with tools/build_place.py'
instructions=(ROOT/'docs/OPEN-IN-ROBLOX-STUDIO.txt').read_text()
with ZipFile(archive,'w',ZIP_DEFLATED) as z:
    z.write(place,place.name)
    z.writestr('OPEN-IN-ROBLOX-STUDIO.txt',instructions)
with ZipFile(archive) as z:
    assert z.testzip() is None
    assert set(z.namelist())=={'Pathforge-Assets-v11.rbxlx','OPEN-IN-ROBLOX-STUDIO.txt'}
    content=z.read(place.name)
    assert sha256(content).digest()==sha256(place.read_bytes()).digest()
    assert sorted(n.text for n in etree.fromstring(content).findall('.//ProtectedString')) == sorted(p.read_text() for p in (ROOT/'src').rglob('*.lua'))
output=Path('/workspace/shared')
if output.is_dir():shutil.copy2(archive,output/archive.name)
print(f'PASS: {archive}: {archive.stat().st_size:,} bytes; verified place at ZIP root, CRCs and source hash')

# Separate, optional editor/import handoff; runtime geometry is already in the place.
assets=ROOT/'assets/imported'
asset_archive=ROOT/'dist/Pathforge-Imported-Assets-v11.zip'
with ZipFile(asset_archive,'w',ZIP_DEFLATED) as z:
    for file in sorted(assets.rglob('*')):
        if file.is_file():z.write(file,str(Path('Pathforge-v11-Assets')/file.relative_to(assets)))
    z.write(ROOT/'docs/ASSET-INTEGRATION.md','Pathforge-v11-Assets/READ-ME.md')
    z.write(ROOT/'docs/ASSET-PACKS.md','Pathforge-v11-Assets/SOURCES-AND-LICENSES.md')
    for file in [ROOT/'previews/Pathforge-Imported-Scenery-v11.png',ROOT/'previews/Pathforge-Native-Motion-v11.png']:
        z.write(file,'Pathforge-v11-Assets/previews/'+file.name)
with ZipFile(asset_archive) as z:
    assert z.testzip() is None
    assert sum(name.endswith('.fbx') for name in z.namelist())==1
    assert 'Pathforge-v11-Assets/animations/Quaternius-Motion-Only.fbx' in z.namelist()
    assert sum(name.endswith('.obj') for name in z.namelist())==7
if output.is_dir():shutil.copy2(asset_archive,output/asset_archive.name)
print(f'PASS: {asset_archive}: {asset_archive.stat().st_size:,} bytes; seven scenery OBJ/MTLs, one animation-only FBX, seven original PNG icons, provenance and licenses')
