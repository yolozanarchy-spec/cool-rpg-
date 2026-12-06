"""Source-derived illustration; not a Studio screenshot or default save."""
from pathlib import Path
import json,math
import bpy
from mathutils import Vector
ROOT=Path(__file__).resolve().parents[1]
source=(ROOT/'tools/render_upgraded_models.py').read_text().split("box('Gallery ground'")[0]
exec(compile(source,str(ROOT/'tools/render_upgraded_models.py'),'exec'),globals())
scene.render.resolution_x=1600;scene.render.resolution_y=1300;scene.cycles.samples=32
layout=json.loads((ROOT/'assets/polish_example_layout.json').read_text())
def pos(x,z,y=0):return ((x-20.5)*4,y,(z-20.5)*4)
def native(name,p,s,c,shape='Block',r=(0,0,0),m='SmoothPlastic'):
 return piece(dict(n=name,p=p,s=s,c=c,shape=shape,r=r,m=m),(0,0,0))
native('Meadow island',(0,-.5,0),(160,1,160),(.37,.56,.29))
for x in range(8):
 for z in range(8):
  shade=((x*17+z*11)%9-4)/255
  native('Grass variation',(-70+x*20,.023,-70+z*20),(20,.035,20),(.36+shade,.55+shade,.27+shade))
native('Utility ground',(0,-.535,90),(160,1,28),(.26,.28,.27))
native('Village lane',(0,.045,85),(152,.05,8),(.59,.54,.42))
native('Fortified north',(0,4.5,-78),(160,9,4),(.51,.58,.54))
for i in range(32):native('Boundary battlement',(-80+(i+.5)*5,9.3,-78),(2.8,1.8,4),(.67,.70,.62))
for x in (-77,77):native('Boundary turret',(x,6,-78),(6,12,6),(.54,.59,.56));native('Turret cap',(x,12,-78),(7,.7,7),(.76,.76,.67))
for i in range(16):
 z=-80+i*160/15
 for side in (-1,1):
  native('Rocky border',(side*83,-1,z),(6,4+i%3,8),(.44,.48,.44),r=(0,(i*13)%24-12,4),m='Metal')
  if i%2==0:
   x=side*91;native('Tree trunk',(x,2,z),(1.4,4,1.4),(.38,.27,.17))
   for j in (1,2):native('Tree canopy',(x,4+j*1.5,z),(5.5-j,5-j,5.5-j),(.20+j*.04,.40+j*.035,.22),shape='Ball')
for w in layout['walls']:
 x,y,z=pos(w['x'],w['z']);native('Wall pier',(x,2.25,z),(2.45,4.5,2.45),(.56,.60,.60))
 for i,(dx,dz) in enumerate(((0,-1),(1,0),(0,1),(-1,0))):
  if int(w['mask'])//2**i%2:
   native('Castle curtain',(x+dx,2.13,z+dz),(2,4.25,2.15) if i in (1,3) else (2.15,4.25,2),(.56,.60,.60))
 native('Mount platform',(x,4.875,z),(3.85,.25,3.85),(.44,.52,.56) if w['mounted'] else (.75,.78,.75))
 for dx in (-1,1):
  for dz in (-1,1):native('Merlon',(x+dx*1.45,4.6,z+dz*1.45),(.65,.60,.65),(.75,.78,.75))
for t in layout['towers']:model(t['kind'],pos(t['x'],t['z'],5 if t['mounted'] else 0))
model('Core',pos(35,20));model('SpawnPad',pos(1,20))
for kind,x in [('BlacksmithStation',6),('MiningStation',20),('ChargingStation',34)]:
 model(kind,pos(x,44))
 for dx in (-6,6):
  px=pos(x,44)[0]+dx;native('Village lamp',(px,1.75,82),(.35,3.5,.35),(.35,.26,.19));native('Lantern',(px,3.55,82),(.65,.75,.65),(.96,.80,.47),m='Neon')
# Same Walker route exported from the actual simulation. Static illustration of the animated overlay.
path=layout['path']
for a,b in zip(path,path[1:]):
 ax,az=(a-1)%40+1,(a-1)//40+1;bx,bz=(b-1)%40+1,(b-1)//40+1
 x1,y,z1=pos(ax,az);x2,y,z2=pos(bx,bz)
 native('Route preview',((x1+x2)/2,.12,(z1+z2)/2),(.20,.10,4) if x1==x2 else (4,.10,.20),(.98,.78,.35),m='Neon')
bpy.ops.object.camera_add(location=(10,-235,245));camera=bpy.context.object;camera.rotation_euler=(Vector((0,8,0))-camera.location).to_track_quat('-Z','Y').to_euler();camera.data.type='ORTHO';camera.data.ortho_scale=218;scene.camera=camera
white=material((.90,.97,.90),'Neon');gold=material((1,.8,.4),'Neon')
def text(value,location,size,mat=white):
 curve=bpy.data.curves.new('Caption','FONT');curve.body=value;curve.size=size;curve.align_x='CENTER';o=bpy.data.objects.new(value,curve);scene.collection.objects.link(o);o.location=location;o.rotation_euler=camera.rotation_euler.copy();o.data.materials.append(mat)
text('PATHFORGE / POLISHED BATTLEFIELD v4',(0,115,12),3.4)
text('CODE-DERIVED RENDER / NOT A ROBLOX STUDIO SCREENSHOT',(0,110,6),1.55)
for title,x in [('BLACKSMITH',6),('MINING GUILD',20),('CORE CHARGING',34)]:
 px,py,pz=pos(x,44);text(title,(px,pz,9),1.65)
x,y,z=pos(1,20);text('ENEMY PORTAL',(x, z-5,4),1.45,gold)
x,y,z=pos(35,20);text('BASTION CORE',(x,z-5,6),1.45,gold)
text('160 x 160 studs / active building / connecting castle walls / real source geometry',(0,-96,1),1.65)
text('Illustrative server-validated layout uses a $10,000 test budget; not the default save.',(0,-104,1),1.15)
for location,power,size in [((0,-30,150),100000,120),((-95,65,100),75000,100),((105,45,115),75000,110)]:
 bpy.ops.object.light_add(type='AREA',location=location);light=bpy.context.object;light.data.energy=power;light.data.size=size;light.rotation_euler=(Vector((0,0,0))-light.location).to_track_quat('-Z','Y').to_euler()
scene.world.node_tree.nodes.get('Background').inputs['Strength'].default_value=.65
out=ROOT/'previews';scene.render.filepath=str(out/'polished-v4-battlefield.png');bpy.ops.wm.save_as_mainfile(filepath=str(out/'polished-v4-battlefield.blend'));bpy.ops.render.render(write_still=True)
