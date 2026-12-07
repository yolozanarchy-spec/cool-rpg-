"""Validate the delivered meshes/import sources and execute actual client API adapters.

Service doubles check allocation, caching and failure behavior, not engine rendering.
"""
import argparse
import base64
import json
import math
import re
import struct
import subprocess
import tempfile
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
p=argparse.ArgumentParser();p.add_argument('--luau',default='luau');a=p.parse_args()
manifest=json.loads((ROOT/'assets/imported/manifest.json').read_text())
assert set(manifest['models'])=={'TerrainTree','TerrainPine','TerrainRock','TerrainHouse','VillageHouse','VillageMarket','VillageTower'}
assert all(info['pack']!='characters' for info in manifest['models'].values()),'Character models must not replace the native units'
assert len(list((ROOT/'src/ReplicatedStorage/Shared/ImportedAssets').glob('*.lua')))==7
total=0
for key,info in manifest['models'].items():
    data=json.loads((ROOT/'assets/imported'/f'{key}.json').read_text())
    module=(ROOT/'src/ReplicatedStorage/Shared/ImportedAssets'/f'{key}.lua').read_text()
    for field in ('vertices','triangles'):
        assert re.search(r' '+field+r'="([^"]+)"',module)[1]==data[field]
    vertices=base64.b64decode(data['vertices'],validate=True)
    triangles=base64.b64decode(data['triangles'],validate=True)
    assert len(vertices)==info['vertices']*6 and len(triangles)==info['triangles']*7
    assert data['size']==info['size'] and all(0<s<40 for s in data['size'])
    assert info['triangles']<20000
    points=[[(v[i]/65535-.5)*data['size'][i] for i in range(3)] for v in struct.iter_unpack('<HHH',vertices)]
    for x,y,z,color in struct.iter_unpack('<HHHB',triangles):
        assert max(x,y,z)<len(points) and color<len(data['colors']) and len({x,y,z})==3
        e=[points[y][i]-points[x][i] for i in range(3)];f=[points[z][i]-points[x][i] for i in range(3)]
        cross=[e[1]*f[2]-e[2]*f[1],e[2]*f[0]-e[0]*f[2],e[0]*f[1]-e[1]*f[0]]
        assert sum(v*v for v in cross)>1e-16,(key,'collapsed triangle')
    source=ROOT/'assets/imported/studio-import'/f'{key}.obj'
    lines=source.read_text().splitlines()
    assert sum(s.startswith('v ') for s in lines)==info['vertices']
    assert sum(s.startswith('f ') for s in lines)==info['triangles']
    assert source.with_suffix('.mtl').is_file()
    if info['animationsInFBX']:
        fbx=source.with_name(key+'-rigged.fbx')
        assert fbx.read_bytes().startswith(b'Kaydara FBX Binary') and 'Walk' in info['animationsInFBX'] and 'Idle' in info['animationsInFBX']
    total+=info['triangles']
assert (ROOT/'assets/imported/kenney-ui/License.txt').read_text().find('CC0')>=0

def literal(value):
    return '[========[\n'+value+'\n]========]'

harness=r'''
local function load(source,env) local f=assert(loadstring(source));setfenv(f,env or getfenv());return f() end
local Decode=load(__DECODE__)
local words={'','f','fo','foo','foob','fooba','foobar'}
for i,encoded in ipairs({'','Zg==','Zm8=','Zm9v','Zm9vYg==','Zm9vYmE=','Zm9vYmFy'}) do assert(buffer.tostring(Decode.base64(encoded))==words[i]) end
local data={size={2,4,2},vertexCount=3,triangleCount=1,colors={{1,0,0}},vertices='AAAAAAAA//8AAAAAAAAA//8A',triangles='AAABAAIAAA=='}
-- Fixture bytes: three independent corners, one red triangle.
data.vertices=__VERTICES__;data.triangles=__TRIANGLES__
assert(buffer.len(Decode.geometry(data))==18)
local broken=table.clone(data);broken.vertices='AAAA';assert(not pcall(Decode.geometry,broken))
broken=table.clone(data);broken.vertexCount=65536;assert(not pcall(Decode.geometry,broken))
broken=table.clone(data);broken.triangles=__BAD_FACE__;assert(not pcall(Decode.geometry,broken))
local allocated,meshparts,warnings=0,0,0
local AssetService={fail=false,objects={}}
function AssetService:CreateEditableMesh()
 allocated+=1;if self.fail then error('API disabled fixture') end
 local o={vertices={},faces={},colors={},normals=0,destroyed=false}
 function o:AddVertex(v) table.insert(self.vertices,v);return #self.vertices end
 function o:AddColor(c,alpha) assert(alpha==1);table.insert(self.colors,c);return #self.colors end
 function o:AddTriangle(x,y,z) assert(self.vertices[x] and self.vertices[y] and self.vertices[z]);table.insert(self.faces,{x,y,z});return #self.faces end
 function o:SetFaceColors(face,colors) assert(self.faces[face]);assert(colors[1]==1 and colors[2]==1 and colors[3]==1) end
 function o:AddNormal() self.normals+=1;return self.normals end
 function o:SetFaceNormals(face,normals) assert(self.faces[face] and #normals==3) end
 function o:Destroy() self.destroyed=true end
 table.insert(self.objects,o);return o
end
local function node(kind)
 local o={ClassName=kind,attributes={}}
 function o:SetAttribute(k,v) self.attributes[k]=v end
 function o:GetAttribute(k) return self.attributes[k] end
 function o:GetPropertyChangedSignal() return {Connect=function() return {Disconnect=function() end} end} end
 return o
end
function AssetService:CreateMeshPartAsync(content,options)
 meshparts+=1;assert(content.object==self.objects[#self.objects]);assert(options.CollisionFidelity=='Box')
 return node('MeshPart')
end
local sources={FindFirstChild=function(_,kind) if kind=='Test' or kind=='Other' then return data end end}
local shared={PackedAssetData=Decode,WaitForChild=function() return sources end}
local service={GetService=function(_,name) return name=='AssetService' and AssetService or {Shared=shared} end}
local queued={}
local tasks={spawn=function(fn) table.insert(queued,fn) end,wait=function() end}
local function vector(x,y,z) return {X=x,Y=y,Z=z} end
local enum=setmetatable({},{__index=function() return setmetatable({},{__index=function(_,k) return k end}) end})
local env=setmetatable({game=service,require=function(v) return v end,task=tasks,Instance={new=node},Vector3={new=vector,zero=vector(0,0,0)},Color3={new=vector,fromRGB=vector},CFrame={new=function() return {} end},Enum=enum,Content={fromObject=function(o) return {object=o} end},warn=function() warnings+=1 end},{__index=getfenv()})
local F=load(__FACTORY__,env)
local first,second,missing
F.request('Test',function(model) first=model end);F.request('Test',function(model) second=model end)
assert(allocated==0 and #queued==1,'Concurrent requests started extra workers')
table.remove(queued,1)()
assert(first and first==second and allocated==1 and meshparts==1,'Mesh cache duplicated template allocations')
assert(F.cache.Test.backing and not F.cache.Test.backing.destroyed,'Backing mesh was discarded while clones still reference it')
local o=AssetService.objects[1];assert(#o.vertices==3 and #o.faces==1 and o.normals==1)
assert(math.abs(o.vertices[1].X+1)<.001 and math.abs(o.vertices[2].Y-2)<.001)
F.request('Test',function(model) assert(model==first) end);assert(allocated==1)
F.request('Unknown',function(model) missing=model==nil end);assert(missing and allocated==1)
AssetService.fail=true
local retained=false
F.request('Other',function(model) retained=model==nil end);table.remove(queued,1)()
assert(retained and F.disabled and warnings==1,'Disabled API did not preserve a clean fallback')
F.request('Other',function(model) assert(model==nil) end);assert(allocated==2,'Failed asset was retried every frame')
assert(first.PrimaryPart.CanCollide==false and first.PrimaryPart.CanQuery==false)
print('PASS: actual packed decoder + Mesh API adapter; valid geometry, corrupt/budget rejects, one-worker/shared-template cache, retained backing data, missing assets and API-disabled fallback')
local images=0
shared.KenneyUIData=load(__ICONS__)
function AssetService:CreateEditableImage(options)
 images+=1
 local image={}
 function image:WritePixelsBuffer(origin,size,pixels) assert(buffer.len(pixels)==size.X*size.Y*4) end
 function image:Destroy() self.destroyed=true end
 return image
end
env.Vector2={new=function(x,y) return {X=x,Y=y} end,zero={X=0,Y=0}}
env.UDim2={fromOffset=function(x,y) return {x,y} end,new=function(...) return {...} end}
env.UDim={new=function(...) return {...} end}
local K=load(__KENNEY__,env)
assert(K.forLabel('AUTO SKIP: OFF')=='Repeat' and K.forLabel('START RUN')=='Play')
local button=node('TextButton');button.Text='CONFIRM';button.TextColor3={};button.TextTransparency=0
for _=1,100 do assert(K.add(button,'Check')) end
assert(images==1 and button.Text=='CONFIRM','Icons changed accessible text or duplicated image backing')
for _,key in ipairs({'Close','Star','Next','Back','Play','Repeat'}) do K.add(button,key) end
assert(images==7,'Unbounded UI texture cache')
local Failed=load(__KENNEY__,env)
AssetService.CreateEditableImage=function() error('API disabled fixture') end
assert(Failed.add(button,'Check')==nil and Failed.disabled and button.Text=='CONFIRM')
print('PASS: actual Kenney image adapter; exact RGBA sizes, seven shared images, text labels preserved, graceful disabled-API fallback')
'''
verts=struct.pack('<HHHHHHHHH',0,0,0,65535,65535,0,0,0,65535)
encoded=lambda b:json.dumps(base64.b64encode(b).decode())
code=(harness.replace('__DECODE__',literal((ROOT/'src/ReplicatedStorage/Shared/PackedAssetData.lua').read_text()))
      .replace('__FACTORY__',literal((ROOT/'src/StarterPlayer/StarterPlayerScripts/AssetMeshFactory.lua').read_text()))
      .replace('__ICONS__',literal((ROOT/'src/ReplicatedStorage/Shared/KenneyUIData.lua').read_text()))
      .replace('__KENNEY__',literal((ROOT/'src/StarterPlayer/StarterPlayerScripts/KenneyUI.lua').read_text()))
      .replace('__VERTICES__',encoded(verts)).replace('__TRIANGLES__',encoded(struct.pack('<HHHB',0,1,2,0)))
      .replace('__BAD_FACE__',encoded(struct.pack('<HHHB',0,1,4,0))))
with tempfile.TemporaryDirectory(prefix='pathforge-assets-') as td:
    file=Path(td)/'assets.luau';file.write_text(code)
    result=subprocess.run([a.luau,str(file)],capture_output=True,text=True)
    print(result.stdout,end='');assert result.returncode==0,result.stderr
print(f'PASS: seven scenery meshes, {total:,} non-degenerate triangles, bounded extents, exact Luau buffers, matching OBJ/MTL sources, Kenney CC0 license and no imported character meshes')
print('Boundary: client API calls executed against service doubles; real Roblox rendering/permissions are untested here.')
