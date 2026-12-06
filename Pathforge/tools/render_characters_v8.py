"""Render exact v8 specialist geometry; explicitly not an engine screenshot."""
from pathlib import Path
import bpy
from mathutils import Vector
ROOT=Path(__file__).resolve().parents[1]
source=(ROOT/'tools/render_upgraded_models.py').read_text().split("box('Gallery ground'")[0]
exec(compile(source,str(ROOT/'tools/render_upgraded_models.py'),'exec'),globals())
scene.cycles.samples=40;scene.render.resolution_x=1600;scene.render.resolution_y=1000
box('Character stage',(0,0,-.25),(32,17,.5),(.085,.10,.12))
placements=[(-10,'Brawler','FRONTLINE FIGHTER'),(-3.5,'Sniper','SCOPED MARKSMAN'),(3.5,'Engineer','REPAIR SPECIALIST'),(10,'Pyromancer','FIRE MAGE')]
for x,kind,_ in placements:model(kind,(x,0,0))
bpy.ops.object.camera_add(location=(1,-32,22));cam=bpy.context.object;cam.rotation_euler=(Vector((0,0,1.3))-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.type='ORTHO';cam.data.ortho_scale=35;scene.camera=cam
white=material((.88,.92,.96),'Neon')
def text(value,position,size):
 data=bpy.data.curves.new('Label','FONT');data.body=value;data.align_x='CENTER';data.size=size
 o=bpy.data.objects.new(value,data);scene.collection.objects.link(o);o.location=position;o.rotation_euler=cam.rotation_euler.copy();data.materials.append(white)
text('PATHFORGE / SPECIALISTS',(0,6.4,4.2),.68)
text('NATIVE PART CHARACTERS / SAME GAMEPLAY STATS AND FOOTPRINTS',(0,5.2,3.5),.30)
for x,kind,role in placements:text(kind.upper(),(x,-2.8,.3),.43);text(role,(x,-3.9,.2),.27)
text('SOURCE-DERIVED BLENDER RENDER / NOT A ROBLOX STUDIO SCREENSHOT',(0,-6.5,.2),.27)
for location,power,size in [((0,-8,23),4900,18),((-16,6,16),2800,12),((16,6,17),3100,12)]:
 bpy.ops.object.light_add(type='AREA',location=location);light=bpy.context.object;light.data.energy=power;light.data.size=size;light.rotation_euler=(Vector((0,0,0))-light.location).to_track_quat('-Z','Y').to_euler()
out=ROOT/'previews';scene.render.filepath=str(out/'characters-v8.png');bpy.ops.wm.save_as_mainfile(filepath=str(out/'characters-v8.blend'));bpy.ops.render.render(write_still=True)
