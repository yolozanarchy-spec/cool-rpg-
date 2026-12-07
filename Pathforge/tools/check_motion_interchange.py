"""Optional Blender round-trip check: animation-only FBX must have zero mesh objects."""
from pathlib import Path
import bpy
ROOT=Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.fbx(filepath=str(ROOT/'assets/imported/animations/Quaternius-Motion-Only.fbx'))
assert not [o for o in bpy.data.objects if o.type=='MESH'],'Character geometry was exported despite the user instruction'
arms=[o for o in bpy.data.objects if o.type=='ARMATURE'];assert len(arms)==1
assert len(arms[0].data.bones)>=20
names=[a.name for a in bpy.data.actions]
for clip in ['Idle','Walk','Run','Punch','SwordSlash','Shoot_OneHanded','PickUp']:
 assert any(clip in name for name in names),clip
assert len(names)==17
print('PASS: re-imported armature-only FBX: zero character meshes, one armature,',len(arms[0].data.bones),'bones and all 17 actions')
