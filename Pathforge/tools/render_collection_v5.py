"""Render shipped batch-one tower geometry. Not a Roblox Studio screenshot."""
from pathlib import Path
import math,bpy
from mathutils import Vector
ROOT=Path(__file__).resolve().parents[1]
source=(ROOT/'tools/render_upgraded_models.py').read_text().split("box('Gallery ground'")[0]
exec(compile(source,str(ROOT/'tools/render_upgraded_models.py'),'exec'),globals())
scene.cycles.samples=40;scene.render.resolution_x=1600;scene.render.resolution_y=1000
box('Collection display',(0,0,-.3),(31,19,.6),(.035,.065,.075))
names=('Pyromancer','Cryomancer','Tesla','Artillery');xs=(-10.5,-3.5,3.5,10.5)
for x,kind in zip(xs,names):model(kind,(x,0,0))
bpy.ops.object.camera_add(location=(0,-32,26));camera=bpy.context.object;camera.rotation_euler=(Vector((0,0,1))-camera.location).to_track_quat('-Z','Y').to_euler();camera.data.type='ORTHO';camera.data.ortho_scale=36;scene.camera=camera
gold=material((.98,.80,.42),'Neon');white=material((.82,.95,.91),'Neon')
def text(value,pos,size,mat=white):
 t=bpy.data.curves.new('Caption','FONT');t.body=value;t.align_x='CENTER';t.size=size;o=bpy.data.objects.new(value,t);scene.collection.objects.link(o);o.location=pos;o.rotation_euler=camera.rotation_euler.copy();o.data.materials.append(mat)
text('P A T H F O R G E  /  COLLECTION v5',(0,7,5),.8,gold)
text('FOUR NEW PLAYABLE TOWERS / ORIGINAL NATIVE PART GEOMETRY',(0,6.3,3.8),.32)
for x,kind,role in zip(xs,names,('FIRE SPLASH + BURN','CHILL + FREEZE','CHAIN LIGHTNING','MINIMUM-RANGE MORTAR')):
 text(kind.upper(),(x,-3.1,.5),.40,gold);text(role,(x,-4.3,.25),.25)
text('SOURCE-DERIVED BLENDER RENDER / NOT A ROBLOX STUDIO SCREENSHOT',(0,-7.1,.25),.27)
for location,power,size in [((0,-8,23),4700,17),((-16,6,15),2600,12),((15,5,18),2900,12)]:
 bpy.ops.object.light_add(type='AREA',location=location);light=bpy.context.object;light.data.energy=power;light.data.size=size;light.rotation_euler=(Vector((0,0,0))-light.location).to_track_quat('-Z','Y').to_euler()
out=ROOT/'previews';scene.render.filepath=str(out/'collection-v5-towers.png');bpy.ops.wm.save_as_mainfile(filepath=str(out/'collection-v5-towers.blend'));bpy.ops.render.render(write_still=True)
