"""Package the importable Roblox project, then inspect the delivered ZIP and place."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
from hashlib import sha256
from lxml import etree
import argparse
import json
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument('--output-dir', type=Path, default=ROOT.parent / 'shared')
a = parser.parse_args()
subprocess.run([sys.executable, str(ROOT / 'tools/build_place.py')], check=True)
subprocess.run([sys.executable, str(ROOT / 'tools/pack_studio_download.py')], check=True)
a.output_dir.mkdir(parents=True, exist_ok=True)
files = sorted(p for p in ROOT.rglob('*') if p.is_file() and '__pycache__' not in p.parts and '.git' not in p.parts and p.suffix not in ('.zip', '.blend1', '.blend2'))
manifest = {str(p.relative_to(ROOT)): sha256(p.read_bytes()).hexdigest() for p in files if p.name != 'SHA256SUMS.json'}
(ROOT / 'SHA256SUMS.json').write_text(json.dumps(manifest, indent=2) + '\n')
files = sorted(p for p in ROOT.rglob('*') if p.is_file() and '__pycache__' not in p.parts and '.git' not in p.parts and p.suffix not in ('.zip', '.blend1', '.blend2'))
output = a.output_dir / 'Pathforge-prototype.zip'
with ZipFile(output, 'w', ZIP_DEFLATED) as z:
    for p in files:
        z.write(p, str(Path('Pathforge') / p.relative_to(ROOT)))
with ZipFile(output) as z:
    assert z.testzip() is None
    names = z.namelist()
    assert 'Pathforge/dist/Pathforge-Assets-v11.rbxlx' in names
    assert 'Pathforge/default.project.json' in names
    place = etree.fromstring(z.read('Pathforge/dist/Pathforge-Assets-v11.rbxlx'))
    embedded = [s.text for s in place.findall('.//ProtectedString')]
    sources = [z.read(n).decode() for n in names if n.startswith('Pathforge/src/') and n.endswith('.lua')]
    assert sorted(embedded) == sorted(sources)
    for name, expected in manifest.items():
        assert sha256(z.read('Pathforge/' + name)).hexdigest() == expected
for filename in ('Pathforge.rbxlx', 'Pathforge-Assets-v11.rbxlx', 'Pathforge-3D-Models.rbxmx', 'Pathforge-Assets-v11-Studio.zip', 'Pathforge-Imported-Assets-v11.zip'):
    shutil.copy2(ROOT / 'dist' / filename, a.output_dir / filename)
print(f'PASS: {output}: {output.stat().st_size:,} bytes, {len(files)} files, all CRCs/hashes/source embeddings valid')
