local V={};V.__index=V
local function part(parent,name,size,color)
 local p=Instance.new("Part");p.Name=name;p.Size=size;p.Color=color;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.Material=Enum.Material.Neon;p.CastShadow=false;p.Parent=parent;return p
end
local function beam(p,a,b,width)
 local length=(b-a).Magnitude;p.Size=Vector3.new(width,width,math.max(.02,length));p.CFrame=CFrame.lookAt((a+b)/2,b)
end
function V.new(config)
 local folder=Instance.new("Folder");folder.Name="PathforgeClientVisuals";folder.Parent=workspace
 local path=Instance.new("Folder");path.Name="ExpectedRoute";path.Parent=folder
 local range=Instance.new("Folder");range.Name="TowerRange";range.Parent=folder
 local self=setmetatable({config=config,folder=folder,path=path,range=range,pathOn=true,pool={}},V)
 self.ghost=part(folder,"PlacementPreview",Vector3.new(3.8,.35,3.8),Color3.fromRGB(107,239,180));self.ghost.Transparency=1
 for _=1,60 do local p=part(folder,"AttackTrace",Vector3.one,Color3.fromRGB(255,222,138));p.Transparency=1;table.insert(self.pool,{part=p,life=0}) end
 return self
end
function V:pos(x,z,y) local c=self.config;return Vector3.new((x-(c.GridSize+1)/2)*c.CellSize,y,(z-(c.GridSize+1)/2)*c.CellSize) end
function V:placement(x,z,valid,rotation,mounted)
 if not x then self.ghost.Transparency=1;return end
 self.ghost.Color=if valid then Color3.fromRGB(105,239,176) else Color3.fromRGB(255,102,99)
 self.ghost.Transparency=.35;self.ghost.CFrame=CFrame.new(self:pos(x,z,mounted and 5.4 or .35))*CFrame.Angles(0,math.rad(rotation),0)
end
function V:updateState(state,selected)
 local pathKey=tostring(self.pathOn)..state.routeMode..table.concat(state.path,",")
 if pathKey~=self.pathKey then
  self.pathKey=pathKey;self.path:ClearAllChildren()
  if self.pathOn then
   local previous=nil
   for _,k in ipairs(state.path) do
    local x=(k-1)%self.config.GridSize+1;local z=math.floor((k-1)/self.config.GridSize)+1;local position=self:pos(x,z,.16)
    if previous then local p=part(self.path,"Route",Vector3.one,if state.routeMode=="Peaceful" then Color3.fromRGB(111,223,204) else Color3.fromRGB(242,185,99));p.Transparency=.25;beam(p,previous,position,.16) end
    previous=position
   end
  end
 end
 local tower=nil;if selected then for _,t in ipairs(state.towers) do if t.x==selected.x and t.z==selected.z then tower=t end end end
 local key=tower and tower.id..":"..tower.stats.Range or "none"
 if key~=self.rangeKey then
  self.rangeKey=key;self.range:ClearAllChildren()
  if tower and tower.stats.Range>0 then
   local center=self:pos(tower.x,tower.z,.25);local r=tower.stats.Range
   for i=1,64 do local a=(i-1)/64*math.pi*2;local b=i/64*math.pi*2
    local p=part(self.range,"Range",Vector3.one,Color3.fromRGB(129,216,246));p.Transparency=.25
    beam(p,center+Vector3.new(math.cos(a)*r,0,math.sin(a)*r),center+Vector3.new(math.cos(b)*r,0,math.sin(b)*r),.18)
   end
  end
 end
end
function V:effects(effects)
 for _,e in ipairs(effects) do
  local slot=nil;for _,s in ipairs(self.pool) do if s.life<=0 then slot=s;break end end
  if not slot then break end
  slot.life=.18;slot.part.Color=if e.kind=="Enemy" then Color3.fromRGB(255,115,95) else Color3.fromRGB(247,226,158)
  beam(slot.part,self:pos(e.x,e.z,3),self:pos(e.tx,e.tz,2),.15);slot.part.Transparency=0
 end
end
function V:update(dt) for _,s in ipairs(self.pool) do if s.life>0 then s.life=math.max(0,s.life-dt);s.part.Transparency=1-s.life/.18 end end end
return V
