"""Extract original Quaternius motion only; never export/import a character mesh.

Blender: --background --disable-autoexec --python-exit-code 1 --python this -- --input DIR
"""
import argparse
import hashlib
import json
import math
import sys
from pathlib import Path
import bpy
from mathutils import Matrix

ROOT=Path(__file__).resolve().parents[1]
p=argparse.ArgumentParser();p.add_argument('--input',type=Path,required=True)
a=p.parse_args(sys.argv[sys.argv.index('--')+1:])
source=a.input/'characters/Blends/Knight_Male.blend'
bpy.ops.wm.open_mainfile(filepath=str(source),load_ui=False,use_scripts=False)
if bpy.context.object and bpy.context.object.mode!='OBJECT':bpy.ops.object.mode_set(mode='OBJECT')
arm=next(o for o in bpy.context.scene.objects if o.type=='ARMATURE')
fps=bpy.context.scene.render.fps/bpy.context.scene.render.fps_base
actions={action.name:action for action in bpy.data.actions}
assert {'Idle','Walk','Run','Punch','SwordSlash','Shoot_OneHanded','PickUp'}<=set(actions)
channels={'Body':'Torso','Head':'Head'}
for prefix,group in [('UpperArm','Arm'),('UpperLeg','Leg')]:
    for side in ('L','R'):
        name=prefix+'.'+side
        channels[group+('Pos' if (arm.matrix_world@arm.data.bones[name].head_local).x>0 else 'Neg')]=name
order=['Body','Head','ArmNeg','ArmPos','LegNeg','LegPos']
basis=Matrix(((1,0,0),(0,0,1),(0,-1,0)))
arm.animation_data.action=actions['Idle'];bpy.context.scene.frame_set(int(actions['Idle'].frame_range[0]));bpy.context.view_layer.update()
reference={group:(arm.matrix_world@arm.pose.bones[name].matrix).to_quaternion().copy() for group,name in channels.items()}
base_hips=(arm.matrix_world@arm.pose.bones['Hips'].matrix).translation.z
data={'source':source.name,'sourceSHA256':hashlib.sha256(source.read_bytes()).hexdigest(),
      'author':'Quaternius','license':'CC0 (creator published pack page)',
      'sourceFPS':fps,'sampleFPS':20,'channels':channels,'order':order,'clips':{}}
for name,action in actions.items():
    start,end=map(float,action.frame_range);duration=(end-start)/fps
    if duration<=0:continue
    arm.animation_data.action=action
    count=max(2,math.ceil(duration*20)+1);frames=[]
    for i in range(count):
        frame=start+(end-start)*i/(count-1)
        bpy.context.scene.frame_set(math.floor(frame),subframe=frame%1);bpy.context.view_layer.update()
        dy=max(-.10,min(.10,((arm.matrix_world@arm.pose.bones['Hips'].matrix).translation.z-base_hips)*.7))
        row=[round(dy,6)]
        for group in order:
            pose=(arm.matrix_world@arm.pose.bones[channels[group]].matrix).to_quaternion()
            rotation=(basis@(pose@reference[group].inverted()).to_matrix()@basis.transposed()).to_quaternion().normalized()
            if rotation.w<0:rotation.negate()
            row.extend(round(v,6) for v in (rotation.x,rotation.y,rotation.z,rotation.w))
        frames.append(row)
    data['clips'][name]={'duration':round(duration,6),'frames':frames}
out=ROOT/'assets/imported/animations';out.mkdir(parents=True,exist_ok=True)
(out/'clips.json').write_text(json.dumps(data,separators=(',',':'))+'\n')
lines=['-- Original Quaternius motion, retargeted to the existing native characters. CC0.',
       '-- No supplied character geometry is included.', 'return {channels={'+','.join('"'+v+'"' for v in order)+'},clips={']
for name,clip in data['clips'].items():
    lines.append(' ["'+name+'"]={duration='+str(clip['duration'])+',frames={')
    lines.extend('  {'+','.join(map(str,row))+'},' for row in clip['frames'])
    lines.append(' }},')
lines.append('}}')
(ROOT/'src/ReplicatedStorage/Shared/NativeAnimationClips.lua').write_text('\n'.join(lines)+'\n')
# Animation-only interchange file. Explicitly select the armature, never Body.
for obj in bpy.context.scene.objects:obj.select_set(False)
arm.select_set(True);bpy.context.view_layer.objects.active=arm
bpy.ops.export_scene.fbx(filepath=str(out/'Quaternius-Motion-Only.fbx'),use_selection=True,
    object_types={'ARMATURE'},add_leaf_bones=False,bake_anim=True,
    bake_anim_use_all_actions=True,bake_anim_use_nla_strips=False,axis_forward='-Z',axis_up='Y')
print('PASS: extracted',len(data['clips']),'original animation clips, six native body channels, no character geometry')
