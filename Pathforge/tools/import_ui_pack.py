"""Prepare a few CC0 Kenney controls; retain originals and embed white alpha masks."""
import argparse
import base64
import hashlib
import json
import shutil
from pathlib import Path
from PIL import Image

ROOT=Path(__file__).resolve().parents[1]
p=argparse.ArgumentParser();p.add_argument('--input',type=Path,required=True);a=p.parse_args()
selection={'Close':'Grey/Default/icon_cross.png','Check':'Grey/Default/icon_checkmark.png',
           'Star':'Grey/Default/star.png','Next':'Grey/Default/arrow_basic_e_small.png',
           'Back':'Grey/Default/arrow_basic_w_small.png',
           'Play':'Extra/Default/icon_play_light.png','Repeat':'Extra/Default/icon_repeat_light.png'}
out=ROOT/'assets/imported/kenney-ui';out.mkdir(parents=True,exist_ok=True)
rows=[];manifest={}
for key,path in selection.items():
    source=a.input/'PNG'/path;im=Image.open(source).convert('RGBA')
    # White masks allow flat, accessible tinting without source gradients.
    pixels=b''.join(bytes((255,255,255,p[3])) for p in im.getdata())
    rows.append(f' {key}={{width={im.width},height={im.height},pixels="{base64.b64encode(pixels).decode()}"}},')
    shutil.copy2(source,out/(key+'.png'))
    manifest[key]={'source':'PNG/'+path,'size':list(im.size),'sha256':hashlib.sha256(source.read_bytes()).hexdigest()}
license_file=next(a.input.glob('License.txt'));shutil.copy2(license_file,out/'License.txt')
(out/'manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
(ROOT/'src/ReplicatedStorage/Shared/KenneyUIData.lua').write_text('-- Generated Kenney UI Pack 2.0 alpha masks; CC0; originals in assets/imported/kenney-ui.\nreturn {\n'+'\n'.join(rows)+'\n}\n')
print('PASS: embedded',len(rows),'bounded Kenney icons and retained original license/PNGs')
