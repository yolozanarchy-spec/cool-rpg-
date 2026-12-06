"""Build a self-contained Roblox place with native models and a visible edit-mode gallery."""
from pathlib import Path
from lxml import etree
import argparse, math, json, subprocess, sys
ROOT=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser();parser.add_argument('--output',type=Path,default=ROOT/'dist'/'Pathforge-Inventory-v7.rbxlx');args=parser.parse_args()
subprocess.run([sys.executable,str(ROOT/'tools/create_models.py')],check=True)
models=json.loads((ROOT/'assets/models.json').read_text())['models']
root=etree.Element('roblox',version='4')
for v in ('null','nil'):etree.SubElement(root,'External').text=v
serial=0

def item(parent,cls,name,source=None):
 global serial
 serial+=1;o=etree.SubElement(parent,'Item',{'class':cls,'referent':f'RBX{serial:08d}'})
 p=etree.SubElement(o,'Properties');etree.SubElement(p,'string',name='Name').text=name
 if source is not None:etree.SubElement(p,'ProtectedString',name='Source').text=etree.CDATA(source)
 return o,p

def val(p,tag,name,value):etree.SubElement(p,tag,name=name).text=str(value).lower() if isinstance(value,bool) else str(value)
def vec(p,name,v):
 q=etree.SubElement(p,'Vector3',name=name)
 for k,t in zip('XYZ',v):etree.SubElement(q,k).text=str(t)
def color(p,name,v):
 q=etree.SubElement(p,'Color3',name=name)
 for k,t in zip('RGB',v):etree.SubElement(q,k).text=str(t)
def matrix(r):
 x,y,z=map(math.radians,r);cx,sx=math.cos(x),math.sin(x);cy,sy=math.cos(y),math.sin(y);cz,sz=math.cos(z),math.sin(z)
 return [[cy*cz,-cy*sz,sy],[cx*sz+sx*sy*cz,cx*cz-sx*sy*sz,-sx*cy],[sx*sz-cx*sy*cz,sx*cz+cx*sy*sz,cx*cy]]
def mul(a,b):return [[sum(a[i][k]*b[k][j] for k in range(3)) for j in range(3)] for i in range(3)]
def cf(p,name,pos,rotation):
 q=etree.SubElement(p,'CoordinateFrame',name=name)
 for k,t in zip(('X','Y','Z'),pos):etree.SubElement(q,k).text=str(t)
 for i in range(3):
  for j in range(3):etree.SubElement(q,f'R{i}{j}').text=str(rotation[i][j])
def block(parent,name,pos,size,col,shape='Block',r=(0,0,0),mat='SmoothPlastic',transparent=0):
 o,p=item(parent,'WedgePart' if shape=='Wedge' else 'Part',name);size=list(size);rotation=matrix(r)
 if shape=='Cylinder':size=[size[1],size[0],size[2]];rotation=mul(rotation,matrix((0,0,90)))
 vec(p,'size',size);cf(p,'CFrame',pos,rotation);val(p,'Color3uint8','Color3uint8',(255<<24)|(round(col[0]*255)<<16)|(round(col[1]*255)<<8)|round(col[2]*255))
 for n,v in [('Anchored',True),('CanCollide',False),('CanTouch',False),('CanQuery',False),('CastShadow',mat!='Neon')]:val(p,'bool',n,v)
 val(p,'float','Transparency',transparent)
 if shape!='Wedge':val(p,'token','shape',{'Block':1,'Ball':0,'Cylinder':2}[shape])
 val(p,'token','Material',{'SmoothPlastic':272,'Metal':1088,'Neon':288,'Slate':800}[mat])
 val(p,'token','TopSurface',0);val(p,'token','BottomSurface',0)
 return o,p

def model(parent,name,position=(0,0,0),prefix=None,face_camera=False):
 m,mp=item(parent,'Model',prefix or name)
 anchor,_=block(m,'Root',position,(.1,.1,.1),(0,0,0),transparent=1)
 val(mp,'Ref','PrimaryPart',anchor.get('referent'))
 for d in models[name]['parts']:
  block(m,d['n'],tuple(d['p'][i]+position[i] for i in range(3)),d['s'],d['c'],d['shape'],d['r'],d['m'])
 if face_camera:
  # Present front-facing art to the default +Z Studio camera.
  for node in m.findall('Item'):
   if node.get('class') not in ('Part','WedgePart'):continue
   transform=node.find('Properties/CoordinateFrame[@name="CFrame"]')
   for component,index in [('X',0),('Z',2)]:transform.find(component).text=str(2*position[index]-float(transform.find(component).text))
   for row in (0,2):
    for col in range(3):element=transform.find(f'R{row}{col}');element.text=str(-float(element.text))
 return m,anchor

def label(anchor,text,height=5.5):
 gui,p=item(anchor,'BillboardGui','Nameplate');val(p,'bool','AlwaysOnTop',True);val(p,'float','MaxDistance',600);vec(p,'StudsOffset',(0,height,0))
 q=etree.SubElement(p,'UDim2',name='Size')
 for k,v in [('XS',0),('XO',180),('YS',0),('YO',38)]:etree.SubElement(q,k).text=str(v)
 t,tp=item(gui,'TextLabel','Title');val(tp,'string','Text',text);val(tp,'float','TextSize',15);color(tp,'TextColor3',(.85,.96,.91));val(tp,'float','BackgroundTransparency',1);val(tp,'float','TextStrokeTransparency',.25)
 q=etree.SubElement(tp,'UDim2',name='Size')
 for k,v in [('XS',1),('XO',0),('YS',1),('YO',0)]:etree.SubElement(q,k).text=str(v)

def directory(parent,path):
 for f in sorted(path.iterdir()):
  if f.is_dir():node,_=item(parent,'Folder',f.name);directory(node,f)
  elif f.suffix=='.lua':
   name=f.stem;cls='ModuleScript'
   if name.endswith('.server'):name,cls=name[:-7],'Script'
   elif name.endswith('.client'):name,cls=name[:-7],'LocalScript'
   item(parent,cls,name,f.read_text())
workspace,wp=item(root,'Workspace','Workspace');camera,cp=item(workspace,'Camera','Camera');val(wp,'Ref','CurrentCamera',camera.get('referent'))
# Fixed editor camera facing the display. Runtime uses its strategy CameraController.
pos=(0,56,62);target=(0,1,-10)
def norm(a):l=math.sqrt(sum(v*v for v in a));return [v/l for v in a]
def cross(a,b):return [a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]]
back=norm([pos[i]-target[i] for i in range(3)]);right=norm(cross([0,1,0],back));up=cross(back,right)
cf(cp,'CFrame',pos,[[right[i],up[i],back[i]] for i in range(3)]);cf(cp,'Focus',target,matrix((0,0,0)));val(cp,'float','FieldOfView',52)
gallery,_=item(workspace,'Folder','ModelShowcase')
floor,fp=block(gallery,'Display platform',(0,-.35,0),(64,.7,76),(.11,.17,.19));fp.find('bool[@name="CanCollide"]').text='true'
for x in range(-32,33,4):block(gallery,'Grid line',(x,.015,0),(.035,.025,74),(.20,.30,.31))
for z in range(-32,33,4):block(gallery,'Grid line',(0,.015,z),(62,.025,.035),(.20,.30,.31))
for i,name in enumerate(('Brawler','Sniper','Summoner','Banker','Engineer')):
 m,anchor=model(gallery,name,((i-2)*7,0,-6),face_camera=True);label(anchor,name.upper())
for i,name in enumerate(('Walker','Runner','Tank','Berserker','Healer')):
 m,anchor=model(gallery,name,((i-2)*7,0,7),face_camera=True);label(anchor,name.upper(),3.8)
model(gallery,'Wall',(25,0,-3),face_camera=True);m,anchor=model(gallery,'Sniper',(25,5,-3),prefix='WallMountedSniper',face_camera=True);label(anchor,'PROTECTED SNIPER',5.7)
m,anchor=model(gallery,'Core',(25,0,8),face_camera=True);label(anchor,'BASTION CORE',6)
for i,name in enumerate(('Pyromancer','Cryomancer','Tesla','Artillery','King')):
 m,anchor=model(gallery,name,((i-2)*10,0,-18),face_camera=True);label(anchor,name.upper(),5.5)
for i,name in enumerate(('RoyalGuard','RoyalSwordsman','RoyalArcher')):
 m,anchor=model(gallery,name,((i-1)*10,0,18),face_camera=True);label(anchor,name.upper(),3.8)
for x,name,title in [(-14,'BlacksmithStation','BLACKSMITH'),(0,'MiningStation','MINING GUILD'),(14,'ChargingStation','CORE CHARGING')]:
 m,anchor=model(gallery,name,(x,0,-31),face_camera=True);label(anchor,title,6)
# Prebuilt reusable Parts in ServerStorage: visible in Explorer and cloned at runtime.
ss,sp=item(root,'ServerStorage','ServerStorage');library,_=item(ss,'Folder','PathforgeModels')
for name in models:model(library,name)
rs,_=item(root,'ReplicatedStorage','ReplicatedStorage');shared,_=item(rs,'Folder','Shared');directory(shared,ROOT/'src/ReplicatedStorage/Shared')
remotes,_=item(rs,'Folder','Remotes')
for n in ('Action','State','Feedback','Effects'):item(remotes,'RemoteEvent',n)
server,_=item(root,'ServerScriptService','ServerScriptService');directory(server,ROOT/'src/ServerScriptService')
player,_=item(root,'StarterPlayer','StarterPlayer');scripts,_=item(player,'StarterPlayerScripts','StarterPlayerScripts');directory(scripts,ROOT/'src/StarterPlayer/StarterPlayerScripts')
item(root,'StarterGui','StarterGui');lighting,lp=item(root,'Lighting','Lighting');val(lp,'float','ClockTime',14);val(lp,'float','Brightness',2);color(lp,'Ambient',(.5,.57,.6));color(lp,'OutdoorAmbient',(.63,.67,.67))
players,pp=item(root,'Players','Players');val(pp,'bool','CharacterAutoLoads',True)
args.output.parent.mkdir(parents=True,exist_ok=True);xml=etree.tostring(root,xml_declaration=True,encoding='utf-8',pretty_print=True);args.output.write_bytes(xml)
# The generic alias follows the latest build; version-2 artifacts remain untouched.
(ROOT/'dist/Pathforge.rbxlx').write_bytes(xml)
(ROOT/'dist/Pathforge-Inventory-v7.rbxlx').write_bytes(xml)
# A separate insertable asset pack (not the playable place).
pack=etree.Element('roblox',version='4')
folder,_=item(pack,'Folder','PathforgeModels')
for name in models:model(folder,name)
(ROOT/'dist/Pathforge-3D-Models.rbxmx').write_bytes(etree.tostring(pack,xml_declaration=True,encoding='utf-8',pretty_print=True))
parsed=etree.parse(str(args.output));actual=[s.text for s in parsed.findall('.//ProtectedString')];expected=[p.read_text() for p in (ROOT/'src').rglob('*.lua')]
assert sorted(actual)==sorted(expected)
assert len(parsed.findall('.//Item[@class="Script"]'))==1 and len(parsed.findall('.//Item[@class="LocalScript"]'))==1
assert len(parsed.findall('.//Item[@class="RemoteEvent"]'))==4
assert parsed.find('.//Item[@class="Players"]/Properties/bool[@name="CharacterAutoLoads"]').text=='true'
lib=parsed.find('.//Item[@class="ServerStorage"]/Item[@class="Folder"]');assert len(lib.findall('Item[@class="Model"]'))==25
assert parsed.find('.//Item[@class="Workspace"]/Item[@class="Folder"]/Item[@class="Model"]') is not None
print(f'PASS: {args.output}: {len(xml):,} bytes, {len(actual)} exact scripts; 25 prebuilt models, visible showcase, 4 remotes')
