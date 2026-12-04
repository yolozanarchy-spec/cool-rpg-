"""Headless Blender illustration of the actual WorldService placeholder geometry.
Not a Roblox Studio screenshot. Lighting, stage and captions are presentation only.
Run: blender -b --python tools/render_models.py
"""
import bpy, math
from pathlib import Path
from mathutils import Vector
ROOT = Path(__file__).resolve().parents[1]
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
scene=bpy.context.scene
scene.render.engine='CYCLES';scene.cycles.samples=48
scene.cycles.use_denoising=False
scene.render.resolution_x=1800;scene.render.resolution_y=1250;scene.render.resolution_percentage=100
scene.world.color=(.16,.18,.21)
scene.view_settings.view_transform='AgX'
materials={}
def material(name,color,metal=0,emit=0):
 if name in materials:return materials[name]
 m=bpy.data.materials.new(name);m.diffuse_color=(*color,1);m.use_nodes=True
 bs=m.node_tree.nodes.get('Principled BSDF');bs.inputs['Base Color'].default_value=(*color,1);bs.inputs['Roughness'].default_value=.38;bs.inputs['Metallic'].default_value=metal
 if emit:bs.inputs['Emission Color'].default_value=(*color,1);bs.inputs['Emission Strength'].default_value=emit
 materials[name]=m;return m
def cube(name,pos,size,mat):
 bpy.ops.mesh.primitive_cube_add(size=1,location=pos);o=bpy.context.object;o.name=name;o.dimensions=size;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);o.data.materials.append(mat);return o
def sphere(name,pos,size,mat):
 bpy.ops.mesh.primitive_uv_sphere_add(segments=24,ring_count=12,location=pos);o=bpy.context.object;o.name=name;o.scale=tuple(v/2 for v in size);o.data.materials.append(mat)
 for p in o.data.polygons:p.use_smooth=True
 return o
navy=material('Footings',(32/255,42/255,45/255));slate=material('Backdrop',(.045,.07,.085));grid=material('Grid',(.085,.135,.15));wall=material('Wall',tuple(v/255 for v in (131,147,144)))
colors={'Brawler':(.92,.57,.27),'Sniper':(.36,.72,.91),'Summoner':(.67,.48,.92),'Banker':(.96,.79,.28),'Engineer':(.30,.82,.64)}
def tower(kind,x,y,base=0):
 col=colors[kind];m=material(kind,col,.65 if kind=='Banker' else 0)
 cube(kind+' footing',(x,y,base+.3),(3.3,3.3,.6),navy)
 cube(kind+' body',(x,y,base+2),(2.2,2.2,3),m)
 if kind=='Summoner':sphere(kind+' orb',(x,y,base+3.8),(1.7,1.7,1.7),material('Summoner glow',col,emit=1))
 else:cube(kind+' crown',(x,y,base+3.8),(2.7,2.7,.6),material(kind+' light',tuple(v+(1-v)*.18 for v in col)))
 if kind=='Sniper':cube(kind+' barrel',(x,y+1.4,base+3),(.5,3,.5),material('Sniper barrel',(30/255,43/255,50/255)))
 if kind=='Engineer':cube('Repair cross',(x,y,base+4),(.6,3,.6),material('Repair cross',(.85,1,.9)))
# Neutral ground stage, rather than pretending this is a Studio screenshot.
cube('Presentation board',(0,0,-.25),(43,31,.5),slate)
for x in range(-20,21,2):cube('Gridline',(x,0,.005),(.018,29,.012),grid)
for y in range(-14,15,2):cube('Gridline',(0,y,.005),(41,.018,.012),grid)
xs=[-15,-8.5,-2,4.5,11]
for (kind,col),x in zip(colors.items(),xs):tower(kind,x,3)
# Sixth display shows the real five-stud support and the unchanged Sniper above it.
cube('Wall support',(17.5,3,2.5),(3.85,3.85,5),wall);tower('Sniper',17.5,3,5)
enemies={'Walker':(.74,.83,.60),'Runner':(.96,.77,.31),'Tank':(.55,.65,.85),'Berserker':(.91,.38,.34),'Healer':(.42,.87,.72)}
for (kind,col),x in zip(enemies.items(),xs):
 m=material(kind+' enemy',col)
 if kind=='Runner':sphere(kind,(x,-7,1.5),(2,2,2.5),m)
 else:cube(kind,(x,-7,1.5),(2,2,2.5),m)
cube('Bastion core',(17.5,-7,3.5),(3.5,3.5,7),material('Core glow',(97/255,216/255,197/255),emit=.5))
# Camera-facing labels are part of this presentation scene only.
bpy.ops.object.camera_add(location=(1,-37,48));camera=bpy.context.object
camera.rotation_euler=(Vector((1,0,1))-camera.location).to_track_quat('-Z','Y').to_euler();camera.data.type='ORTHO';camera.data.ortho_scale=46;scene.camera=camera
white=material('Typography',(.84,.9,.88),emit=.6);muted=material('Secondary text',(.43,.59,.60),emit=.5)
def label(value,pos,size,mat=white):
 curve=bpy.data.curves.new('Caption','FONT');curve.body=value;curve.align_x='CENTER';curve.size=size;curve.extrude=0
 o=bpy.data.objects.new(value,curve);scene.collection.objects.link(o);o.location=pos;o.rotation_euler=camera.rotation_euler.copy();o.data.materials.append(mat)
label('P A T H F O R G E',(1,13,4.5),1.3)
label('CURRENT 3D PROTOTYPE MODELS  /  SIMPLE ROBLOX PARTS',(1,12,2.8),.47,muted)
for kind,x in zip(colors,xs):label(kind.upper(),(x,-.4,.8),.42)
label('WALL-MOUNTED',(17.5,5,10.2),.38);label('Protected / 50% range',(17.5,5,9.3),.27,muted)
for kind,x in zip(enemies,xs):label(kind.upper(),(x,-9.5,.8),.38)
label('BASTION CORE',(17.5,-9.5,.8),.38)
label('Faithful geometry illustration from WorldService.lua. Blender lighting / labels; not a Studio screenshot.',(1,-13,.7),.31,muted)
for location,energy,size in [((1,-8,28),4500,22),((-18,8,18),2800,16),((20,8,20),3000,16)]:
 bpy.ops.object.light_add(type='AREA',location=location);l=bpy.context.object;l.data.energy=energy;l.data.shape='DISK';l.data.size=size;l.rotation_euler=(Vector((0,0,0))-l.location).to_track_quat('-Z','Y').to_euler()
output=ROOT/'previews';output.mkdir(exist_ok=True)
scene.render.filepath=str(output/'current-3d-models.png')
bpy.ops.wm.save_as_mainfile(filepath=str(output/'current-3d-models.blend'))
bpy.ops.render.render(write_still=True)
