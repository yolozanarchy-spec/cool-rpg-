"""Verify a source-driven screenshot handoff and package it for one-click download."""
from pathlib import Path
from zipfile import ZipFile,ZIP_DEFLATED
from hashlib import sha256
from lxml import etree
from PIL import Image,ImageStat
import json,subprocess,shutil
ROOT=Path(__file__).resolve().parents[1];OUT=ROOT/'handoff/v12-ui'
meta=json.loads((OUT/'SOURCE-MANIFEST.json').read_text())
expected={s['id']+'.png' for s in meta['screens']}|{'32-lobby-layout.png'}
assert {p.name for p in (OUT/'screenshots').glob('*.png')}==expected
images={}
for p in sorted((OUT/'screenshots').glob('*.png')):
 with Image.open(p) as im:
  assert im.width>=1280 and im.height>=900
  assert sum(ImageStat.Stat(im.convert('RGB')).var)>50,'Blank capture: '+p.name
  images[p.name]={'dimensions':list(im.size),'sha256':sha256(p.read_bytes()).hexdigest()}
source=list((ROOT/'src').rglob('*.lua'));copy=list((OUT/'editable-project/src').rglob('*.lua'))
assert len(source)==len(copy)==78
for p in source:assert p.read_bytes()==(OUT/'editable-project'/p.relative_to(ROOT)).read_bytes()
playable=OUT/'playable/Pathforge-Lobby-v12-Studio.zip'
assert playable.read_bytes()==(ROOT/'dist/Pathforge-Lobby-v12-Studio.zip').read_bytes()
with ZipFile(playable) as z:
 assert z.testzip() is None
 place=etree.fromstring(z.read('Pathforge-Lobby-v12.rbxlx'))
 assert sorted(n.text for n in place.findall('.//ProtectedString'))==sorted(p.read_text() for p in source)
assert not subprocess.check_output(['git','diff','--','src','dist'],cwd=ROOT,text=True),'Runtime modified during handoff'
checks={'images':images,'uiStates':31,'lobbyDiagrams':1,'runtimeSources':78,'studioScreenshots':False,'syntheticData':True,'unchangedGameCode':True,'playableSourcesMatch':True,'renderer':'Headless Chromium HTML/CSS + Three.js native-part portraits','limits':'Not a Roblox engine rendering, input, physics, replication or save test.'}
(OUT/'HANDOFF-CHECKS.json').write_text(json.dumps(checks,indent=2)+'\n')
archive=OUT/'Pathforge-v12-UI-Handoff.zip'
files=sorted(p for p in OUT.rglob('*') if p.is_file() and p!=archive and '__pycache__' not in p.parts and p.suffix!='.pyc' and not p.name.endswith('.generated.luau'))
sums={str(p.relative_to(OUT)):sha256(p.read_bytes()).hexdigest() for p in files if p.name!='SHA256SUMS.json'}
(OUT/'SHA256SUMS.json').write_text(json.dumps(sums,indent=2)+'\n');files=[p for p in files if p.name!='SHA256SUMS.json']+[OUT/'SHA256SUMS.json']
with ZipFile(archive,'w',ZIP_DEFLATED) as z:
 for p in files:z.write(p,str(p.relative_to(OUT)))
with ZipFile(archive) as z:
 assert z.testzip() is None
 for name,digest in sums.items():assert sha256(z.read(name)).hexdigest()==digest
 assert sum(n.startswith('screenshots/') and n.endswith('.png') for n in z.namelist())==32
shutil.copy2(archive,Path('/workspace/shared')/archive.name)
print(f'PASS: {archive.name}: {archive.stat().st_size:,} bytes; 32 verified PNGs, 78 exact runtime sources, matched Studio ZIP, CRCs and SHA-256 manifest')
