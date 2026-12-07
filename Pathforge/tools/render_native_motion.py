"""Preview original native models using poses exported by the actual Luau sampler."""
from pathlib import Path
import json
import bpy
from mathutils import Matrix, Quaternion, Vector
ROOT=Path(__file__).resolve().parents[1]
source=(ROOT/'tools/render_upgraded_models.py').read_text().split("box('Gallery ground'")[0]
exec(compile(source,str(ROOT/'tools/render_upgraded_models.py'),'exec'),globals())
scene.render.engine='BLENDER_EEVEE_NEXT';scene.render.resolution_x=1600;scene.render.resolution_y=1000
scene.world.node_tree.nodes['Background'].inputs['Strength'].default_value=.8
poses=json.loads((ROOT/'assets/imported/animations/native-pose-reference.json').read_text())['samples']
conversion=M.to_4x4()
for i,pose in enumerate(poses):
 x=(i%4-1.5)*5.6;y=(i//4)*7.0
 group_data=pose['groups'];rotations={}
 for group,data in group_data.items():
  q=data['rotation'];rotations[group]=Quaternion((q[3],q[0],q[1],q[2])).to_matrix().to_4x4()
 hip=Vector(group_data['Body']['pivot'])
 body=Matrix.Translation(hip)@rotations['Body']@Matrix.Translation(-hip)
 deltas={}
 for group,data in group_data.items():
  pivot=Vector(data['pivot']);anchor=body@pivot if group in ('Head','ArmNeg','ArmPos') else pivot
  deltas[group]=Matrix.Translation((0,pose['bob'],0))@Matrix.Translation(anchor)@rotations[group]@Matrix.Translation(-pivot)
 for d in pose['parts']:
  obj=piece(d,(0,0,0));obj.matrix_world=Matrix.Translation((x,y,0))@conversion@deltas[d['group']]@conversion.inverted()@obj.matrix_world
box('Character stage',(0,2,-.25),(60,60,.5),(.11,.14,.18))
bpy.ops.object.camera_add(location=(0,-27,22));cam=bpy.context.object;cam.rotation_euler=(Vector((0,3.0,1.2))-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.type='ORTHO';cam.data.ortho_scale=29;scene.camera=cam
white=material((.88,.92,.96),'Neon');muted=material((.58,.72,.83),'Neon')
def text(value,pos,size,mat=white):
 data=bpy.data.curves.new('Label','FONT');data.body=value;data.align_x='CENTER';data.size=size
 obj=bpy.data.objects.new(value,data);scene.collection.objects.link(obj);obj.location=pos;obj.rotation_euler=cam.rotation_euler.copy();data.materials.append(mat)
for i,pose in enumerate(poses):
 x=(i%4-1.5)*5.6;y=(i//4)*7.0
 text(pose['kind'],(x,y-1.7,.15),.35)
 text(pose['clip']+' / '+str(pose['time'])+'s',(x,y-2.35,.1),.23,muted)
text('PATHFORGE / ORIGINAL CHARACTERS + PACK MOTION',(0,11.4,3.1),.48)
text('POSES FROM THE ACTUAL LUAU SAMPLER / SIX RIGID BODY GROUPS',(0,10.6,2.4),.26,muted)
text('SOURCE-DERIVED BLENDER RENDER / NOT A ROBLOX STUDIO SCREENSHOT',(0,-5,.1),.25,muted)
for location,power,size in [((0,-8,23),4900,18),((-16,6,16),2800,12),((16,6,17),3100,12)]:
 bpy.ops.object.light_add(type='AREA',location=location);light=bpy.context.object;light.data.energy=power;light.data.size=size;light.rotation_euler=(Vector((0,0,0))-light.location).to_track_quat('-Z','Y').to_euler()
scene.render.filepath=str(ROOT/'previews/Pathforge-Native-Motion-v11.png')
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/'previews/Pathforge-Native-Motion-v11.blend'))
bpy.ops.render.render(write_still=True)
print('PASS: existing native geometry posed by the actual source-animation sampler; no supplied character meshes')
