"""Source-derived Blender previews of the exact embedded v11 geometry, not screenshots."""
import base64
import json
import math
import struct
import sys
from pathlib import Path
import bpy
from mathutils import Vector

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'previews';OUT.mkdir(exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene;scene.render.engine='BLENDER_EEVEE_NEXT'
scene.render.resolution_x=1600;scene.render.resolution_y=1000;scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG';scene.world=bpy.data.worlds.new('World');scene.world.use_nodes=True
scene.world.node_tree.nodes['Background'].inputs['Color'].default_value=(.35,.40,.5,1)
scene.world.node_tree.nodes['Background'].inputs['Strength'].default_value=.9
scene.view_settings.view_transform='Standard'
def material(name,color):
 m=bpy.data.materials.new(name);m.diffuse_color=(*color,1);m.use_nodes=True
 # Runtime Color3s are sRGB. Blender shader inputs use linear values.
 rgb=[v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4 for v in color]
 m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(*rgb,1)
 m.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value=.85
 return m
def block(name,pos,size,color):
 bpy.ops.mesh.primitive_cube_add(size=1,location=pos);o=bpy.context.object;o.name=name;o.dimensions=size;o.data.materials.append(material(name,color));return o
def text(body,pos,size=.32,color=(.88,.91,.94)):
 curve=bpy.data.curves.new('Text','FONT');curve.body=body;curve.size=size;curve.align_x='CENTER';curve.extrude=0
 o=bpy.data.objects.new(body,curve);scene.collection.objects.link(o);o.location=pos;o.rotation_euler=(math.radians(90),0,0)
 mat=material('Text',color);shader=mat.node_tree.nodes['Principled BSDF'];shader.inputs['Emission Color'].default_value=(*color,1);shader.inputs['Emission Strength'].default_value=.7;o.data.materials.append(mat);return o
def mesh(key,x,y,scale=1):
 d=json.loads((ROOT/'assets/imported'/f'{key}.json').read_text());raw=base64.b64decode(d['vertices'])
 # Roblox (X,Y,Z) -> Blender (-X,-Z,Y), seen from their -Z front.
 vertices=[(-((v[0]/65535-.5)*d['size'][0])*scale,-((v[2]/65535-.5)*d['size'][2])*scale,((v[1]/65535)*d['size'][1])*scale) for v in struct.iter_unpack('<HHH',raw)]
 faces=list(struct.iter_unpack('<HHHB',base64.b64decode(d['triangles'])))
 data=bpy.data.meshes.new(key);data.from_pydata(vertices,[],[f[:3] for f in faces]);data.update()
 obj=bpy.data.objects.new(key,data);scene.collection.objects.link(obj);obj.location=(x,y,0)
 for i,c in enumerate(d['colors']):data.materials.append(material(f'{key}{i}',c))
 for p,f in zip(data.polygons,faces):p.material_index=f[3];p.use_smooth=False
 return obj
def setup(camera_pos,target,ortho):
 bpy.ops.object.camera_add(location=camera_pos);camera=bpy.context.object;camera.rotation_euler=(Vector(target)-camera.location).to_track_quat('-Z','Y').to_euler();camera.data.type='ORTHO';camera.data.ortho_scale=ortho;scene.camera=camera
 bpy.ops.object.light_add(type='AREA',location=(-7,-10,20));bpy.context.object.data.energy=3800;bpy.context.object.data.shape='DISK';bpy.context.object.data.size=15
 bpy.ops.object.light_add(type='AREA',location=(10,5,14));bpy.context.object.data.energy=2500;bpy.context.object.data.size=12
 block('Stage',(0,0,-.2),(50,50,.35),(.14,.17,.21))
def clear():
 for o in list(bpy.data.objects):bpy.data.objects.remove(o,do_unlink=True)
def render(name):
 scene.render.filepath=str(OUT/name);bpy.ops.wm.save_as_mainfile(filepath=str(OUT/'Pathforge-Imported-Art-v11.blend'));bpy.ops.render.render(write_still=True)
for key,x,y,scale in [('TerrainTree',-9,-2,1.2),('TerrainPine',-4,-2,1.2),('TerrainRock',1,-2,1),('TerrainHouse',7,-2,.85),('VillageHouse',-9,9,.8),('VillageMarket',0,9,.8),('VillageTower',10,9,.8)]:
 mesh(key,x,y,scale);text(key,(x,y-2.5,.1),.3)
text('PATHFORGE / SCENERY ASSET PASS',(0,-7.8,0),.6)
text('Embedded source geometry / Blender preview / not a Roblox Studio screenshot',(0,-8.8,0),.25,(.63,.72,.80))
setup((0,-32,30),(0,3.5,2),41);render('Pathforge-Imported-Scenery-v11.png')
print('PASS: rendered exact embedded source meshes in a clearly labelled scenery reference image')
