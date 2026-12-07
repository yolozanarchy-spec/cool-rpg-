"""Run with Blender --background --disable-autoexec --python this_file -- --input DIR.

The uploaded blends are data: scripts and saved UI are never loaded. A small,
curated subset becomes embedded, vertex-coloured geometry plus Studio import
sources. The runtime does not download or execute any asset-pack code.
"""
import argparse
import base64
import hashlib
import json
import math
import struct
import sys
from pathlib import Path

import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument('--input', type=Path, required=True)
args = parser.parse_args(sys.argv[sys.argv.index('--') + 1:])
OUT = ROOT / 'assets/imported'
MODULES = ROOT / 'src/ReplicatedStorage/Shared/ImportedAssets'
OUT.mkdir(parents=True, exist_ok=True)
MODULES.mkdir(parents=True, exist_ok=True)

# key, source pack, original file, maximum height, maximum footprint, animation
SELECTION = [
    ('TerrainTree', 'nature', 'CommonTree_1', 7.0, 3.8, False),
    ('TerrainPine', 'nature', 'PineTree_1', 7.5, 3.8, False),
    ('TerrainRock', 'nature', 'Rock_1', 3.0, 3.7, False),
    ('TerrainHouse', 'rts', 'Houses_FirstAge_1_Level1', 5.8, 7.7, False),
    ('VillageHouse', 'rts', 'Houses_SecondAge_2_Level1', 9.0, 13.0, False),
    ('VillageMarket', 'rts', 'Market_SecondAge_Level1', 7.0, 13.0, False),
    ('VillageTower', 'rts', 'WatchTower_SecondAge_Level1', 13.0, 9.0, False),
]
# Character models are deliberately excluded: the user requested animation only.
selected_keys={row[0] for row in SELECTION}
for path in MODULES.glob('*.lua'):
    if path.stem not in selected_keys:path.unlink()
for path in OUT.glob('*.json'):
    if path.stem not in selected_keys and path.stem!='manifest':path.unlink()
for path in (OUT/'studio-import').glob('*'):
    if path.stem not in selected_keys:path.unlink()

def encode(data):
    return base64.b64encode(data).decode('ascii')

def srgb(v):
    return max(0, min(1, 12.92*v if v <= .0031308 else 1.055*v**(1/2.4)-.055))

manifest = {'version': 11, 'coordinateSystem': 'Roblox Y-up, front -Z',
            'author': 'Quaternius', 'license': 'CC0 (creator published pack pages)',
            'models': {}}
for key, pack, stem, max_height, max_width, animated in SELECTION:
    source = args.input / pack / 'Blends' / (stem + '.blend')
    assert source.is_file(), source
    bpy.ops.wm.open_mainfile(filepath=str(source), load_ui=False, use_scripts=False)
    if bpy.context.object and bpy.context.object.mode != 'OBJECT':
        bpy.ops.object.mode_set(mode='OBJECT')
    # Bake a relaxed Idle pose. The separate FBX retains the original rig/actions.
    for obj in bpy.context.scene.objects:
        if obj.type == 'ARMATURE' and obj.animation_data and 'Idle' in bpy.data.actions:
            obj.animation_data.action = bpy.data.actions['Idle']
    bpy.context.scene.frame_set(1)
    bpy.context.view_layer.update()
    depsgraph = bpy.context.evaluated_depsgraph_get()
    vertices, faces, palette = [], [], []
    for obj in list(bpy.context.scene.objects):
        if obj.type != 'MESH' or obj.hide_render:
            continue
        evaluated = obj.evaluated_get(depsgraph)
        mesh = evaluated.to_mesh()
        mesh.calc_loop_triangles()
        offset = len(vertices)
        for v in mesh.vertices:
            co = obj.matrix_world @ v.co
            vertices.append([co.x, co.z, -co.y])  # source front +Y -> Roblox -Z; proper rotation
        for tri in mesh.loop_triangles:
            mat = mesh.materials[tri.material_index] if tri.material_index < len(mesh.materials) else None
            color = [round(srgb(c), 5) for c in (mat.diffuse_color[:3] if mat else (.4, .4, .4))]
            if color not in palette:
                palette.append(color)
            indices = [offset + i for i in tri.vertices]
            if len(set(indices)) == 3:
                faces.append(indices + [palette.index(color)])
        evaluated.to_mesh_clear()
    lo = [min(v[i] for v in vertices) for i in range(3)]
    hi = [max(v[i] for v in vertices) for i in range(3)]
    extent = [hi[i]-lo[i] for i in range(3)]
    scale = min(max_height/extent[1], max_width/max(extent[0], extent[2]))
    size = [round(v*scale, 6) for v in extent]
    centre = [(lo[i]+hi[i])/2 for i in range(3)]
    positions = [[(v[i]-centre[i])*scale for i in range(3)] for v in vertices]
    assert len(vertices) < 65536 and len(palette) < 256
    quantized = [[round((v[i]/size[i]+.5)*65535) for i in range(3)] for v in positions]
    decoded = [Vector([(v[i]/65535-.5)*size[i] for i in range(3)]) for v in quantized]
    # Some RTS meshes contain zero-area source faces. Reject these after packing,
    # so runtime normals never depend on a collapsed/invalid triangle.
    faces = [f for f in faces if (decoded[f[1]]-decoded[f[0]]).cross(decoded[f[2]]-decoded[f[0]]).length_squared > 1e-16]
    packed_vertices = b''.join(struct.pack('<HHH', *v) for v in quantized)
    packed_faces = b''.join(struct.pack('<HHHB', *f) for f in faces)
    data = {'size': size, 'vertexCount': len(positions), 'triangleCount': len(faces),
            'vertices': encode(packed_vertices), 'triangles': encode(packed_faces), 'colors': palette}
    # JSON uses the same packed buffers as the Luau module and is renderable offline.
    (OUT / (key+'.json')).write_text(json.dumps(data, separators=(',', ':'))+'\n')
    lines = ['-- Generated by tools/import_asset_packs.py; Quaternius CC0.', 'return {',
             ' size={'+','.join(map(str, size))+'},',
             f' vertexCount={len(positions)},triangleCount={len(faces)},',
             ' colors={'+','.join('{'+','.join(map(str,c))+'}' for c in palette)+'},',
             ' vertices="'+data['vertices']+'",', ' triangles="'+data['triangles']+'",', '}']
    (MODULES/(key+'.lua')).write_text('\n'.join(lines)+'\n')
    # Universal static interchange source with original face materials, in Roblox axes.
    model_dir = OUT/'studio-import';model_dir.mkdir(exist_ok=True)
    with (model_dir/(key+'.obj')).open('w') as obj:
        obj.write(f'# Pathforge {key}; source {stem}; Quaternius CC0\nmtllib {key}.mtl\n')
        for v in positions:
            obj.write('v '+' '.join(f'{(c+size[1]/2 if i==1 else c):.6f}' for i,c in enumerate(v))+'\n')
        current = None
        for a,b,c,m in faces:
            if current != m:
                current = m;obj.write(f'usemtl Color{m}\n')
            obj.write(f'f {a+1} {b+1} {c+1}\n')
    (model_dir/(key+'.mtl')).write_text('\n'.join(f'newmtl Color{i}\nKd {c[0]} {c[1]} {c[2]}\nd 1\n' for i,c in enumerate(palette)))
    if animated:
        bpy.ops.object.select_all(action='DESELECT')
        for obj in bpy.context.scene.objects:
            if obj.type in ('MESH','ARMATURE'):obj.select_set(True)
        bpy.ops.export_scene.fbx(filepath=str(model_dir/(key+'-rigged.fbx')), use_selection=True,
            object_types={'ARMATURE','MESH'}, add_leaf_bones=False, bake_anim=True,
            bake_anim_use_all_actions=True, bake_anim_use_nla_strips=False,
            path_mode='AUTO', axis_forward='-Z', axis_up='Y')
    actions = [a.name for a in bpy.data.actions] if animated else []
    manifest['models'][key] = {'pack':pack, 'source':stem+'.blend',
        'sourceSHA256':hashlib.sha256(source.read_bytes()).hexdigest(), 'size':size,
        'vertices':len(vertices), 'triangles':len(faces), 'animationsInFBX':actions,
        'runtimePose':'Idle frame 1' if animated else 'static'}
    print('EXPORTED',key,len(vertices),len(faces),flush=True)
(OUT/'manifest.json').write_text(json.dumps(manifest, indent=2)+'\n')
print('PASS: exported',len(manifest['models']),'safe, scaled, embedded asset models',flush=True)
