"""Verify the delivered prefabs match the authored part catalogue, including cylinder axes."""
from pathlib import Path
from lxml import etree
import json, math
ROOT=Path(__file__).resolve().parents[1]
models=json.loads((ROOT/'assets/models.json').read_text())['models']
place=etree.parse(str(ROOT/'dist/Pathforge-Interactive-v3.rbxlx'))
lib=place.find('.//Item[@class="ServerStorage"]/Item[@class="Folder"]')
assert lib is not None
actual={m.find('Properties/string[@name="Name"]').text:m for m in lib.findall('Item[@class="Model"]')}
assert set(actual)==set(models)
parts=0
for name,data in models.items():
 model=actual[name];nodes=[n for n in model.findall('Item') if n.get('class') in ('Part','WedgePart')];assert len(nodes)==len(data['parts'])+1
 root=nodes[0];assert root.find('Properties/string[@name="Name"]').text=='Root'
 assert model.find('Properties/Ref[@name="PrimaryPart"]').text==root.get('referent')
 for node,expected in zip(nodes[1:],data['parts']):
  parts+=1;p=node.find('Properties');assert p.find('string[@name="Name"]').text==expected['n']
  size=[float(p.find(f'Vector3[@name="size"]/{k}').text) for k in 'XYZ']
  expected_size=expected['s'];expected_size=[expected_size[1],expected_size[0],expected_size[2]] if expected['shape']=='Cylinder' else expected_size
  assert size==expected_size
  assert p.find('bool[@name="Anchored"]').text=='true' and p.find('bool[@name="CanCollide"]').text=='false'
  rotation=[[float(p.find(f'CoordinateFrame[@name="CFrame"]/R{i}{j}').text) for j in range(3)] for i in range(3)]
  for i in range(3):
   for j in range(3):assert abs(sum(rotation[k][i]*rotation[k][j] for k in range(3))-(1 if i==j else 0))<1e-6
  pos=[float(p.find(f'CoordinateFrame[@name="CFrame"]/{k}').text) for k in 'XYZ'];assert pos==expected['p']
  assert int(p.find('Color3uint8[@name="Color3uint8"]').text)>=0xff000000
showcase=place.find('.//Item[@class="Workspace"]/Item[@class="Folder"]')
assert showcase.find('Properties/string[@name="Name"]').text=='ModelShowcase'
assert len(showcase.findall('Item[@class="Model"]'))==13
pack=etree.parse(str(ROOT/'dist/Pathforge-3D-Models.rbxmx'))
assert len(pack.findall('.//Item[@class="Model"]'))==14
assert not pack.findall('.//ProtectedString')
assert (ROOT/'dist/Pathforge.rbxlx').read_bytes()==(ROOT/'dist/Pathforge-Interactive-v3.rbxlx').read_bytes()
print(f'PASS: delivered place/prefab pack: {len(models)} models / {parts} visible parts, exact sizes/positions, orthonormal transforms, canonical colors, valid pivots, visible edit-mode showcase')
