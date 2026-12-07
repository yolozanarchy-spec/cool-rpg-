"""Execute the real visual adapter with property/vector doubles, not the Roblox renderer."""
from pathlib import Path
import argparse, subprocess, tempfile
ROOT=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser();parser.add_argument('--luau',default='luau');args=parser.parse_args()
def literal(s):
    marker='='*8
    assert ']'+marker+']' not in s
    return '['+marker+'[\n'+s+'\n]'+marker+']'
harness=r'''
local created=0;local Object={};local Methods={}
function Object.__index(o,k) return Methods[k] or o.p[k] end
function Object.__newindex(o,k,v)
 if k=='Parent' then
  local old=o.p.Parent;if old then local i=table.find(old.p.children,o);if i then table.remove(old.p.children,i) end end
  if v then table.insert(v.p.children,o) end
 end;o.p[k]=v
end
local function node(kind) created+=1;return setmetatable({p={ClassName=kind,children={},Transparency=0}},Object) end
function Methods:SetAttribute(k,v) self.p['attr_'..k]=v end
function Methods:GetAttribute(k) return self.p['attr_'..k] end
function Methods:ClearAllChildren() for _,c in ipairs(table.clone(self.p.children)) do c:Destroy() end end
function Methods:Destroy() self:ClearAllChildren();self.Parent=nil;self.destroyed=true end
function Methods:Stop() self.stopped=true end
function Methods:Play() self.played=true end
local Vec={}
function Vec.__index(v,k) if k=='Magnitude' then return math.sqrt(v.X*v.X+v.Y*v.Y+v.Z*v.Z) end end
local function vector(x,y,z) return setmetatable({X=x,Y=y,Z=z},Vec) end
function Vec.__add(a,b) return vector(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
function Vec.__sub(a,b) return vector(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
function Vec.__mul(a,b) if type(a)=='number' then a,b=b,a end;return vector(a.X*b,a.Y*b,a.Z*b) end
function Vec.__div(a,b) return vector(a.X/b,a.Y/b,a.Z/b) end
local vector3={new=vector,one=vector(1,1,1),zero=vector(0,0,0)}
local color={new=function(...) return {...} end,fromRGB=function(...) return {...} end}
local enum=setmetatable({},{__index=function(t,k) local a=setmetatable({},{__index=function(_,v) return v end});rawset(t,k,a);return a end})
local workspace=node('Workspace');local lighting={};local sound=node('SoundService');local shared={}
local game={GetService=function(_,name) return ({ReplicatedStorage={Shared=shared},Lighting=lighting,SoundService=sound})[name] end}
local env=setmetatable({game=game,workspace=workspace,Instance={new=node},Enum=enum,Color3=color,Vector3=vector3,
 CFrame={new=function(v) return {Position=v} end,lookAt=function(a,b) assert((b-a).Magnitude>0);return {from=a,to=b} end}}, {__index=getfenv()})
env.os={clock=function() return 0 end}
env.require=function(v) return v end
local function load(s) local f=assert(loadstring(s));setfenv(f,env);return f() end
shared.RoutePresentation=load(__PRESENTATION__)
local Visual=load(__VISUAL__);local v=Visual.new({GridSize=40,CellSize=4,MaxExtraPortals=4})
local s={phase='Combat',routeMode='Combat',path={1,2,3,4},goal={x=4,z=1},towers={},portalRoutes={
 {id='Primary',colorIndex=1,state='Active',path={1,2,3,4}},
 {id='Portal1',colorIndex=2,state='Warning',path={42,2,3,4}}
}}
local function visible(parts) local n=0;for _,p in ipairs(parts) do if p.Transparency<1 then n+=1 end end;return n end
v:updateState(s,nil);v:update(.1)
assert(visible(v.routeSegments)==4 and visible(v.routeStarts)==2 and visible(v.routeDots)==32)
for _,p in ipairs(v.routeStarts) do assert(p.Position.Y>.37,'Entrance marker is hidden inside the portal pad') end
assert((v.routeDots[5].Position-v.routeDots[21].Position).Magnitude>.01,'Equal-length routes stack colored motes on their shared tail')
local base=created;for _=1,40 do v:updateState(s,nil);v:update(.1) end;assert(created==base,'Repeated snapshots leak route parts')
s.portalRoutes[2].path={42,43,3,4};v:updateState(s,nil);assert(visible(v.routeSegments)==5)
local rebuilt=created;for _=1,30 do v:updateState(s,nil) end;assert(created==rebuilt)
v.pathOn=false;v:updateState(s,nil);v:update(.1);assert(visible(v.routeSegments)==0 and visible(v.routeStarts)==0 and visible(v.routeDots)==0)
v.pathOn=true;v:updateState(s,nil);v:cycleQuality();v:cycleQuality();assert(v.quality=='Low');v:update(.1)
assert(visible(v.routeSegments)==5 and visible(v.routeDots)==0,'Low quality hides entrance trails')
v:cycleQuality();v:update(.1);assert(visible(v.routeDots)==32)
local all={};for i=1,5 do
 local path={};for z=i,2,-1 do table.insert(path,(z-1)*40+2) end;table.insert(path,2);table.insert(path,3);table.insert(path,4)
 table.insert(all,{id='P'..i,colorIndex=i,state='Active',path=path})
end
s.portalRoutes=all;v:updateState(s,nil);v:update(.1);assert(visible(v.routeStarts)==5 and #v.routeDots==80)
local colors={};for _,p in ipairs(v.routeStarts) do if p.Transparency<1 then colors[table.concat(p.Color,',')]=true end end
local colorCount=0;for _ in pairs(colors) do colorCount+=1 end;assert(colorCount==5)
local maximum=created;for _=1,30 do v:clear();assert(visible(v.routeSegments)==0 and visible(v.routeStarts)==0 and visible(v.routeDots)==0);v:updateState(s,nil);v:update(.1) end
assert(created==maximum and #v.routeDots==80,'Match changes leak parts or exceed mote budget')
v:clear();s.portalRoutes={};v:updateState(s,nil);v:update(.1);assert(visible(v.routeSegments)==0 and visible(v.routeStarts)==0)
s.portalRoutes=nil;v:updateState(s,nil);v:update(.1);assert(visible(v.routeStarts)==1 and visible(v.routeSegments)==3 and visible(v.routeDots)==16)
print('PASS: actual VisualController draws every portal, updates secondary routes, merges common beams, hides all trails together, retains Low-quality lines and reuses capped 80-mote pools across repeated snapshots/matches')
print('Boundary: 3D property/vector doubles do not run Roblox rendering, camera occlusion, replication or device performance.')
'''
script=harness.replace('__PRESENTATION__',literal((ROOT/'src/ReplicatedStorage/Shared/RoutePresentation.lua').read_text())).replace('__VISUAL__',literal((ROOT/'src/StarterPlayer/StarterPlayerScripts/VisualController.lua').read_text()))
with tempfile.TemporaryDirectory(prefix='pathforge-routes-') as directory:
    file=Path(directory)/'routes.luau';file.write_text(script)
    result=subprocess.run([args.luau,str(file)],capture_output=True,text=True)
    print(result.stdout,end='')
    if result.returncode:raise SystemExit(result.stderr)
