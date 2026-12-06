"""Source-derived King/Royal army preview, not a Roblox Studio screenshot."""
from pathlib import Path
import bpy
from mathutils import Vector
ROOT=Path(__file__).resolve().parents[1]
source=(ROOT/'tools/render_upgraded_models.py').read_text().split("box('Gallery ground'")[0]
exec(compile(source,str(ROOT/'tools/render_upgraded_models.py'),'exec'),globals())
scene.cycles.samples=40;scene.render.resolution_x=1600;scene.render.resolution_y=1050
box('Royal display',(0,0,-.3),(33,20,.6),(.035,.065,.075))
placements=[(-10,'King','KING','CORE ARMY COMMANDER'),(-3,'RoyalGuard','ROYAL GUARD','200 HP / FRONTLINE'),(4,'RoyalSwordsman','ROYAL SWORDSMAN','80 HP / MELEE'),(11,'RoyalArcher','ROYAL ARCHER','48 HP / RANGED')]
for x,kind,_,_ in placements:model(kind,(x,0,0))
bpy.ops.object.camera_add(location=(0,-34,27));camera=bpy.context.object;camera.rotation_euler=(Vector((0,0,1.4))-camera.location).to_track_quat('-Z','Y').to_euler();camera.data.type='ORTHO';camera.data.ortho_scale=38;scene.camera=camera
gold=material((.98,.80,.42),'Neon');white=material((.82,.95,.91),'Neon')
def text(value,pos,size,mat=white):
 t=bpy.data.curves.new('Caption','FONT');t.body=value;t.align_x='CENTER';t.size=size;o=bpy.data.objects.new(value,t);scene.collection.objects.link(o);o.location=pos;o.rotation_euler=camera.rotation_euler.copy();o.data.materials.append(mat)
text('P A T H F O R G E  /  KING AND THE ROYAL ARMY',(0,7.5,5),.64,gold)
text('SHIPPED NATIVE MODELS / TROOPS DEPLOY FROM YOUR BASTION CORE',(0,6.5,3.8),.31)
for x,_,title,role in placements:
 text(title,(x,-3.3,.5),.37,gold);text(role,(x,-4.5,.3),.26)
text('SOURCE-DERIVED BLENDER RENDER / NOT A ROBLOX STUDIO SCREENSHOT',(0,-7.6,.25),.27)
for location,power,size in [((0,-8,24),4900,18),((-17,7,16),2800,13),((17,6,19),3100,13)]:
 bpy.ops.object.light_add(type='AREA',location=location);light=bpy.context.object;light.data.energy=power;light.data.size=size;light.rotation_euler=(Vector((0,0,0))-light.location).to_track_quat('-Z','Y').to_euler()
out=ROOT/'previews';scene.render.filepath=str(out/'king-v7-army.png');bpy.ops.wm.save_as_mainfile(filepath=str(out/'king-v7-army.blend'));bpy.ops.render.render(write_still=True)
