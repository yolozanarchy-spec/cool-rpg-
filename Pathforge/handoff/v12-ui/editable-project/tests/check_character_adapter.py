"""Execute actual ArtController with native-part/vector/CFrame doubles."""
import argparse
import subprocess
import tempfile
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
p=argparse.ArgumentParser();p.add_argument('--luau',default='luau');a=p.parse_args()
source=(ROOT/'src/StarterPlayer/StarterPlayerScripts/ArtController.lua').read_text()
harness=r'''
local Motion=require('../src/ReplicatedStorage/Shared/CharacterMotion')
local Models=require('../src/ReplicatedStorage/Shared/ModelDefinitions')
local V={};V.__index=function(v,k) if k=='Magnitude' then return math.sqrt(v.X*v.X+v.Y*v.Y+v.Z*v.Z) end;return V[k] end
local function vec(x,y,z) return setmetatable({X=x,Y=y,Z=z},V) end
function V.__add(a,b) return vec(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
function V.__sub(a,b) return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
function V.__unm(a) return vec(-a.X,-a.Y,-a.Z) end
local CF={};CF.__index=CF
local I={1,0,0,0,1,0,0,0,1}
local function frame(position,r) return setmetatable({Position=position,r=r or table.clone(I)},CF) end
local function point(r,v) return vec(r[1]*v.X+r[2]*v.Y+r[3]*v.Z,r[4]*v.X+r[5]*v.Y+r[6]*v.Z,r[7]*v.X+r[8]*v.Y+r[9]*v.Z) end
local function multiply(a,b)
 local r={};for i=0,2 do for j=0,2 do local sum=0;for k=0,2 do sum+=a[i*3+k+1]*b[k*3+j+1] end;r[i*3+j+1]=sum end end;return r
end
function CF.__mul(a,b) return frame(a.Position+point(a.r,b.Position),multiply(a.r,b.r)) end
function CF:Inverse() local r=self.r;local t={r[1],r[4],r[7],r[2],r[5],r[8],r[3],r[6],r[9]};return frame(point(t,-self.Position),t) end
function CF:ToObjectSpace(other) return self:Inverse()*other end
function CF:PointToWorldSpace(p) return self.Position+point(self.r,p) end
function CF:Lerp(other,alpha)
 -- Only endpoint blending is used by these checks. Engine interpolation is untested.
 return alpha>=1 and other or self
end
local function new(x,y,z,qx,qy,qz,qw)
 if type(x)=='table' then return frame(x) end
 local p=vec(x or 0,y or 0,z or 0)
 if not qw then return frame(p) end
 local xx,yy,zz=qx*qx,qy*qy,qz*qz;local xy,xz,yz=qx*qy,qx*qz,qy*qz;local wx,wy,wz=qw*qx,qw*qy,qw*qz
 return frame(p,{1-2*(yy+zz),2*(xy-wz),2*(xz+wy),2*(xy+wz),1-2*(xx+zz),2*(yz-wx),2*(xz-wy),2*(yz+wx),1-2*(xx+yy)})
end
local function signal() return {Connect=function() return {Disconnect=function() end} end} end
local now=1
local world={Name='Pathforge',DescendantAdded=signal()}
local function character(kind,scale)
 local root={Name='Root',Parent=world,CFrame=new(),Position=vec(0,0,0),CanCollide=false}
 local model={Name=kind,Parent=world,attributes={ArtKind=kind,GridX=10,GridZ=10,HP=100},parts={root},PrimaryPart=root,scale=scale or 1}
 function model:GetAttribute(k) return self.attributes[k] end
 function model:GetScale() return self.scale end
 function model:IsA(k) return k=='Model' end
 function model:FindFirstChild(k) return k=='Root' and root or nil end
 function model:GetDescendants() return self.parts end
 function root:IsA(k) return k=='BasePart' end
 for _,d in ipairs(Models[kind].parts) do
  local part={Name=d.n,Parent=model,CFrame=new(d.p[1]*model.scale,d.p[2]*model.scale,d.p[3]*model.scale),CanCollide=false,Color=d.c}
  function part:IsA(k) return k=='BasePart' end;table.insert(model.parts,part)
 end
 return model,root
end
local sword,root=character('RoyalSwordsman',1.8)
function world:GetDescendants() return {sword} end
function world:FindFirstChild() return nil end
local workspace={ChildAdded=signal(),CurrentCamera={CFrame=new(0,3,10)},GetChildren=function() return {world} end,FindFirstChild=function(_,k) return k=='Pathforge' and world or nil end}
local env=setmetatable({game={GetService=function() return {Shared={CharacterMotion=Motion}} end},require=function(v) return v end,workspace=workspace,os={clock=function() return now end},Vector3={new=vec},CFrame={new=new}},{__index=getfenv()})
local fn=assert(loadstring(__SOURCE__));setfenv(fn,env);local A=fn();local art=A.new()
local rootBefore=root.CFrame;local partsBefore=#sword.parts
now=1.3;art:update(.1,false)
assert(art.models[sword] and art.models[sword].mode=='Idle')
local v=art.models[sword]
assert(#v.parts==#sword.parts-1,'Native accessories were omitted or Root was included')
root.Position=vec(1,0,0);root.CFrame=new(1,0,0);rootBefore=root.CFrame
now=1.4;art:update(.1,false);assert(v.mode=='Walk')
sword.attributes.Attacking=true;now=1.5;art:update(.1,false);assert(v.mode=='SwordSlash')
local blade,arm
for _,p in ipairs(v.parts) do if p.name=='Sword blade' then blade=p elseif p.name=='Arm' and p.base.Position.X>0 then arm=p end end
assert(blade and arm and blade.group==arm.group and blade.group=='ArmPos','Weapon did not follow its native hand')
assert((blade.part.CFrame.Position-(root.CFrame*v.pose.ArmPos*blade.base).Position).Magnitude<.0001)
assert(root.CFrame==rootBefore and sword:GetAttribute('HP')==100 and #sword.parts==partsBefore,'Cosmetic animation modified gameplay root/state or replaced character geometry')
art.speed=5;local before=v.clock;now=1.6;art:update(.1,false);assert(math.abs(v.clock-before-.5)<.0001)
local brawler=character('Brawler');art:capture(brawler);art:effects({{kind='Brawler',x=10,z=10}});now=1.7;art:update(.1,false)
assert(art.models[brawler].mode=='Punch','Tower feedback did not drive the supplied attack clip')
sword.Parent=nil;now=1.8;art:update(.1,false);assert(not art.models[sword],'Destroyed character animation did not clean up')
print('PASS: actual ArtController on existing native parts; idle/walk/attack states, attached weapon groups, boss scale, 5x clip time, tower effect triggers, cleanup and unchanged root/HP/geometry')
print('Boundary: CFrame/property doubles do not establish live rendering, interpolation appearance or network behavior.')
'''
code=harness.replace('__SOURCE__','[========[\n'+source+'\n]========]')
with tempfile.NamedTemporaryFile('w',suffix='.luau',dir=ROOT/'tests',delete=False) as f:
    f.write(code);path=Path(f.name)
try:
    result=subprocess.run([a.luau,str(path)],capture_output=True,text=True,cwd=ROOT)
    print(result.stdout,end='');assert result.returncode==0,result.stderr
finally:path.unlink()
