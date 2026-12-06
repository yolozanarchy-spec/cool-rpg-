"""Render the exact shipped model catalogue. Presentation lighting, not a Studio screenshot."""
import bpy, json, math
from pathlib import Path
from mathutils import Vector, Matrix
ROOT=Path(__file__).resolve().parents[1]
models=json.loads((ROOT/'assets/models.json').read_text())['models']
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
scene=bpy.context.scene;scene.render.engine='CYCLES';scene.cycles.samples=48;scene.cycles.use_denoising=False
scene.render.resolution_x=1800;scene.render.resolution_y=1550;scene.render.resolution_percentage=100
scene.world.use_nodes=True;scene.world.node_tree.nodes.get('Background').inputs['Color'].default_value=(.28,.34,.38,1);scene.world.node_tree.nodes.get('Background').inputs['Strength'].default_value=.45
scene.view_settings.view_transform='AgX'
M=Matrix(((1,0,0),(0,0,1),(0,1,0)))
def rotation(r):
 x,y,z=map(math.radians,r)
 return Matrix.Rotation(x,3,'X') @ Matrix.Rotation(y,3,'Y') @ Matrix.Rotation(z,3,'Z')
cache={}
def material(color,kind='SmoothPlastic'):
 key=str(color)+kind
 if key in cache:return cache[key]
 mat=bpy.data.materials.new(kind);mat.diffuse_color=(*color,1);mat.use_nodes=True;b=mat.node_tree.nodes.get('Principled BSDF')
 b.inputs['Base Color'].default_value=(*color,1);b.inputs['Roughness'].default_value=.44;b.inputs['Metallic'].default_value=.5 if kind=='Metal' else .05
 if kind=='Neon':b.inputs['Emission Color'].default_value=(*color,1);b.inputs['Emission Strength'].default_value=.8
 cache[key]=mat;return mat

def piece(d,offset):
 pos=Vector((d['p'][0]+offset[0],d['p'][2]+offset[2],d['p'][1]+offset[1]))
 if d['shape']=='Wedge':
  verts=[(-.5,-.5,-.5),(.5,-.5,-.5),(-.5,-.5,.5),(.5,-.5,.5),(-.5,.5,.5),(.5,.5,.5)]
  verts=[(x,z,y) for x,y,z in verts]
  mesh=bpy.data.meshes.new('Wedge');mesh.from_pydata(verts,[],[(0,1,3,2),(2,3,5,4),(0,2,4),(1,5,3),(0,4,5,1)]);mesh.update()
  import bmesh
  bm=bmesh.new();bm.from_mesh(mesh);bmesh.ops.recalc_face_normals(bm,faces=bm.faces);bm.to_mesh(mesh);bm.free()
  o=bpy.data.objects.new(d['n'],mesh);scene.collection.objects.link(o);o.location=pos;bpy.context.view_layer.objects.active=o;o.select_set(True)
 elif d['shape']=='Cylinder':bpy.ops.mesh.primitive_cylinder_add(vertices=32,radius=.5,depth=1,location=pos)
 elif d['shape']=='Ball':bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=8,radius=.5,location=pos)
 else:bpy.ops.mesh.primitive_cube_add(size=1,location=pos)
 o=bpy.context.object;o.name=d['n'];o.dimensions=(d['s'][0],d['s'][2],d['s'][1]);bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
 o.rotation_euler=(M @ rotation(d['r']) @ M.transposed()).to_euler();o.data.materials.append(material(d['c'],d['m']))
 return o

def model(name,offset):
 collection=bpy.data.collections.new(name);scene.collection.children.link(collection)
 for d in models[name]['parts']:
  o=piece(d,offset)
  for c in list(o.users_collection):c.objects.unlink(o)
  collection.objects.link(o)

def box(name,pos,size,color):return piece(dict(n=name,p=(pos[0],pos[2],pos[1]),s=(size[0],size[2],size[1]),r=[0,0,0],shape='Block',c=color,m='SmoothPlastic'),(0,0,0))
box('Gallery ground',(0,0,-.3),(45,50,.6),(.025,.055,.065))
for x in range(-21,22,2):box('Grid',(x,0,.01),(.02,32,.01),(.055,.12,.13))
for y in range(-23,20,2):box('Grid',(0,y,.01),(43,.02,.01),(.055,.12,.13))
xs=(-17.5,-10.5,-3.5,3.5,10.5)
for x,name in zip(xs,('Brawler','Sniper','Summoner','Banker','Engineer')):model(name,(x,0,4))
model('Wall',(17.5,0,4));model('Sniper',(17.5,5,4))
for x,name in zip(xs,('Walker','Runner','Tank','Berserker','Healer')):model(name,(x,0,-8))
model('Core',(17.5,0,-8))
bpy.ops.object.camera_add(location=(1,-50,49));camera=bpy.context.object;camera.rotation_euler=(Vector((1,-3,1))-camera.location).to_track_quat('-Z','Y').to_euler();camera.data.type='ORTHO';camera.data.ortho_scale=52;scene.camera=camera
white=material((.84,.92,.90),'Neon');muted=material((.40,.63,.63),'Neon')
def label(value,pos,size,mat=white):
 t=bpy.data.curves.new('Caption','FONT');t.body=value;t.align_x='CENTER';t.size=size
 o=bpy.data.objects.new(value,t);scene.collection.objects.link(o);o.location=pos;o.rotation_euler=camera.rotation_euler.copy();o.data.materials.append(mat)
label('P A T H F O R G E',(1,15.5,4.5),1.25)
label('IMPLEMENTED NATIVE MODELS / POLISH v4',(1,14.5,2.8),.50,muted)
for x,name in zip(xs,('BRAWLER','SNIPER','SUMMONER','BANKER','ENGINEER')):label(name,(x,.2,1),.43)
label('WALL-MOUNTED',(17.5,5.6,10.2),.37);label('Protected / 50% range',(17.5,5.4,9.3),.26,muted)
for x,name in zip(xs,('WALKER','RUNNER','TANK','BERSERKER','HEALER')):label(name,(x,-10.5,.5),.38)
label('BASTION CORE',(17.5,-10.6,.5),.38)
for x,kind,title in [(-12,'BlacksmithStation','BLACKSMITH'),(0,'MiningStation','MINING GUILD'),(12,'ChargingStation','CORE CHARGING')]:
 model(kind,(x,0,-21));label(title,(x,-24.6,.5),.38)
label('Built from the same native part definitions embedded in the Roblox place. Blender render, not a Studio screenshot.',(1,-27.3,.3),.29,muted)
for loc,energy,size in [((0,-9,25),4400,20),((-18,5,15),2700,14),((20,6,20),3000,14)]:
 bpy.ops.object.light_add(type='AREA',location=loc);light=bpy.context.object;light.data.energy=energy;light.data.shape='DISK';light.data.size=size;light.rotation_euler=(Vector((0,0,0))-light.location).to_track_quat('-Z','Y').to_euler()
output=ROOT/'previews';output.mkdir(exist_ok=True)
scene.render.filepath=str(output/'polished-v4-models.png')
bpy.ops.wm.save_as_mainfile(filepath=str(output/'polished-v4-models.blend'))
bpy.ops.render.render(write_still=True)
