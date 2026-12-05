-- Roblox adapter. The simulation never reads Parts as authoritative state.
local Factory=require(script.Parent.ModelFactory)
local Physics=game:GetService("PhysicsService")
local World={};World.__index=World
local function part(parent,name,size,position,color)
 local p=Instance.new("Part");p.Name=name;p.Anchored=true;p.CanCollide=false;p.Size=size;p.Position=position;p.Color=color;p.Material=Enum.Material.SmoothPlastic;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=parent;return p
end
local function label(p,text,color)
 local gui=Instance.new("BillboardGui");gui.Name="Label";gui.Size=UDim2.fromOffset(145,36);gui.StudsOffset=Vector3.new(0,5.5,0);gui.MaxDistance=250;gui.AlwaysOnTop=true;gui.Parent=p
 local t=Instance.new("TextLabel");t.BackgroundTransparency=1;t.Size=UDim2.fromScale(1,1);t.Font=Enum.Font.GothamBold;t.TextSize=12;t.TextColor3=color;t.TextStrokeTransparency=.35;t.Text=text;t.Parent=gui;return t
end
local function prompt(anchor,title,attributes)
 local p=Instance.new("ProximityPrompt");p.Name="Interact";p.ActionText="Interact";p.ObjectText=title;p.KeyboardKeyCode=Enum.KeyCode.E;p.GamepadKeyCode=Enum.KeyCode.ButtonX
 p.RequiresLineOfSight=false;p.MaxActivationDistance=16;p.HoldDuration=.15;p.Parent=anchor
 for key,value in pairs(attributes) do p:SetAttribute(key,value) end
 return p
end
local function healthBar(anchor,boss)
 local gui=Instance.new("BillboardGui");gui.Name="HealthBar";gui.Size=UDim2.fromOffset(boss and 100 or 60,7);gui.StudsOffset=Vector3.new(0,boss and 7.2 or 3.9,0);gui.MaxDistance=180;gui.AlwaysOnTop=true;gui.Parent=anchor
 local track=Instance.new("Frame");track.Size=UDim2.fromScale(1,1);track.BorderSizePixel=0;track.BackgroundColor3=Color3.fromRGB(38,31,30);track.Parent=gui
 local fill=Instance.new("Frame");fill.Name="Fill";fill.Size=UDim2.fromScale(1,1);fill.BorderSizePixel=0;fill.BackgroundColor3=boss and Color3.fromRGB(240,166,79) or Color3.fromRGB(213,107,91);fill.Parent=track
 return fill
end
local function collisionSetup()
 for _,name in ipairs({"PFAvatar","PFTerrain","PFEnemies","PFSummons","PFTowers","PFDecor"}) do if not Physics:IsCollisionGroupRegistered(name) then Physics:RegisterCollisionGroup(name) end end
 for _,name in ipairs({"PFEnemies","PFSummons","PFTowers","PFDecor","PFAvatar"}) do Physics:CollisionGroupSetCollidable("PFAvatar",name,false) end
 Physics:CollisionGroupSetCollidable("PFAvatar","PFTerrain",true)
end
local function group(model,name)
 for _,p in ipairs(model:GetDescendants()) do if p:IsA("BasePart") then p.CollisionGroup=name end end
end
function World.new(g)
 collisionSetup()
 local self=setmetatable({g=g,objects={}},World)
 local old=workspace:FindFirstChild("Pathforge");if old then old:Destroy() end
 local showcase=workspace:FindFirstChild("ModelShowcase");if showcase then showcase:Destroy() end
 self.root=Instance.new("Folder");self.root.Name="Pathforge";self.root.Parent=workspace
 for _,name in ipairs({"Map","Towers","Walls","Enemies","Summons","Stations"}) do local f=Instance.new("Folder");f.Name=name;f.Parent=self.root;self[name]=f end
 local config=g.config;local size=config.GridSize*config.CellSize
 local floor=part(self.Map,"Battlefield",Vector3.new(size,1,size),Vector3.new(0,-.5,0),Color3.fromRGB(59,72,65));floor.CanCollide=true;floor.CollisionGroup="PFTerrain";floor.Material=Enum.Material.Slate
 local apron=part(self.Map,"UtilityDeck",Vector3.new(size,1,28),Vector3.new(0,-.5,size/2+10),Color3.fromRGB(66,70,68));apron.CanCollide=true;apron.CollisionGroup="PFTerrain"
 for i=0,config.GridSize do
  local offset=-size/2+i*config.CellSize
  local col=if i%5==0 then Color3.fromRGB(105,125,105) else Color3.fromRGB(76,94,81)
  part(self.Map,"Grid",Vector3.new(.045,.025,size),Vector3.new(offset,.02,0),col)
  part(self.Map,"Grid",Vector3.new(size,.025,.045),Vector3.new(0,.02,offset),col)
 end
 self.boundary=part(self.Map,"BlockedBoundary",Vector3.new(size,9,4),Vector3.new(0,4.5,-size/2+2),Color3.fromRGB(38,48,48));self.boundary.CanCollide=false;self.boundary.CollisionGroup="PFDecor"
 self.spawn=Factory.spawn("SpawnPad",self.Map,CFrame.identity);label(self.spawn.PrimaryPart,"ENEMY ENTRY",Color3.fromRGB(255,190,138))
 self.goal=Factory.spawn("Core",self.Map,CFrame.identity);local coreText=label(self.goal.PrimaryPart,"BASTION CORE",Color3.fromRGB(175,255,232));coreText.Parent.StudsOffset=Vector3.new(0,7,0)
 for _,side in ipairs({"North","South","East","West"}) do for _,position in ipairs({10,20,30}) do
  local x=if side=="West" then 1 elseif side=="East" then config.GridSize else position
  local z=if side=="North" then 1 elseif side=="South" then config.GridSize else position
  local p=part(self.Map,"EntryPad",Vector3.new(3.4,.08,3.4),self:position(x,z,.08),Color3.fromRGB(158,111,77));p.Transparency=.35
 end end
 for kind,location in pairs(config.Stations or {}) do
  local at=self:position(location.x,location.z,0);local station=Instance.new("Model");station.Name=kind;station.Parent=self.Stations
  local base=part(station,"Utility pad",Vector3.new(9,.35,8),at+Vector3.new(0,.17,0),Color3.fromRGB(45,53,57));station.PrimaryPart=base
  if kind=="Blacksmith" then
   part(station,"Forge",Vector3.new(4,3,3),at+Vector3.new(0,1.65,0),Color3.fromRGB(94,83,80));local fire=part(station,"Embers",Vector3.new(2,.5,1),at+Vector3.new(0,1.3,-1.6),Color3.fromRGB(238,128,61));fire.Material=Enum.Material.Neon
   part(station,"Anvil",Vector3.new(4,.65,1.5),at+Vector3.new(0,3.4,0),Color3.fromRGB(130,144,147))
  elseif kind=="Mining" then
   for i=-1,1 do local rock=part(station,"Ore",Vector3.new(2.1,2.3,2.1),at+Vector3.new(i*2.3,1.3,0),Color3.fromRGB(93+i*13,138,164));rock.Shape=Enum.PartType.Ball end
  else
   local node=part(station,"Charging crystal",Vector3.new(2,3,2),at+Vector3.new(0,2,0),Color3.fromRGB(96,227,194));node.CFrame*=CFrame.Angles(0,math.pi/4,.2);node.Material=Enum.Material.Neon
  end
  group(station,"PFDecor");prompt(base,kind,{Station=kind});label(base,kind.."  [E / X]",Color3.fromRGB(220,225,209))
 end
 local lighting=game:GetService("Lighting");lighting.ClockTime=14;lighting.Brightness=2;lighting.Ambient=Color3.fromRGB(125,145,155);lighting.OutdoorAmbient=Color3.fromRGB(160,170,170)
 return self
end
function World:position(x,z,y)
 local c=self.g.config;return Vector3.new((x-(c.GridSize+1)/2)*c.CellSize,y,(z-(c.GridSize+1)/2)*c.CellSize)
end
function World:tower(t)
 local model=Factory.spawn(t.kind,self.Towers,CFrame.new(self:position(t.x,t.z,t.wall and 5 or 0))*CFrame.Angles(0,math.rad(t.rotation+180),0))
 model.Name=t.kind.."_"..t.id;model:SetAttribute("GridX",t.x);model:SetAttribute("GridZ",t.z);model:SetAttribute("TowerID",t.id)
 local color=Color3.new(table.unpack(self.g.towerDefs[t.kind].Color))
 local text=label(model.PrimaryPart,"",color:Lerp(Color3.new(1,1,1),.5))
 group(model,"PFTowers");prompt(model.PrimaryPart,t.kind,{GridX=t.x,GridZ=t.z,TowerID=t.id})
 return {model=model,text=text,mounted=t.wall}
end
function World:sync()
 local g=self.g;local seen={}
 self.spawn:PivotTo(CFrame.new(self:position(g.grid.spawn.x,g.grid.spawn.z,0)));self.goal:PivotTo(CFrame.new(self:position(g.grid.goal.x,g.grid.goal.z,0)))
 local side=g.grid.boundary;local size=g.grid.n*g.config.CellSize
 self.boundary.Size=if side=="North" or side=="South" then Vector3.new(size,9,4) else Vector3.new(4,9,size)
 self.boundary.Position=if side=="North" then Vector3.new(0,4.5,-size/2+2) elseif side=="South" then Vector3.new(0,4.5,size/2-2) elseif side=="East" then Vector3.new(size/2-2,4.5,0) else Vector3.new(-size/2+2,4.5,0)
 for _,w in pairs(g.grid.walls) do
  local key="W"..w.id;seen[key]=true
  if not self.objects[key] then self.objects[key]={model=Factory.spawn("Wall",self.Walls,CFrame.new(self:position(w.x,w.z,0)))} end
 end
 for _,t in pairs(g.grid.towers) do
  local key="T"..t.id;seen[key]=true;local v=self.objects[key]
  if v and v.mounted~=t.wall then v.model:Destroy();v=nil end
  if not v then v=self:tower(t);self.objects[key]=v end
  if v.x~=t.x or v.z~=t.z or v.rotation~=t.rotation then
   v.model:PivotTo(CFrame.new(self:position(t.x,t.z,t.wall and 5 or 0))*CFrame.Angles(0,math.rad(t.rotation+180),0));v.x=t.x;v.z=t.z;v.rotation=t.rotation
   v.model:SetAttribute("GridX",t.x);v.model:SetAttribute("GridZ",t.z)
   local interaction=v.model.PrimaryPart:FindFirstChild("Interact");if interaction then interaction:SetAttribute("GridX",t.x);interaction:SetAttribute("GridZ",t.z) end
  end
  v.text.Text=t.kind.."  Lv."..t.level.."  "..math.ceil(t.hp).." HP"..(t.wall and "  [SHIELDED]" or "")
 end
 for id,e in pairs(g.enemies.units) do
  local key="E"..id;seen[key]=true;local v=self.objects[key]
  if not v then
   local model=Factory.spawn(e.kind,self.Enemies,CFrame.new(self:position(e.x,e.z,0)),e.boss and 1.8 or 1)
   group(model,"PFEnemies");v={model=model,health=healthBar(model.PrimaryPart,e.boss),lastX=e.x,lastZ=e.z,angle=0};self.objects[key]=v
  end
  local dx,dz=e.x-v.lastX,e.z-v.lastZ
  if dx*dx+dz*dz>.00001 then v.angle=math.atan2(-dx,-dz) end
  v.model:PivotTo(CFrame.new(self:position(e.x,e.z,0))*CFrame.Angles(0,v.angle,0));v.lastX=e.x;v.lastZ=e.z
  v.health.Size=UDim2.fromScale(math.clamp(e.hp/e.maxHP,0,1),1)
 end
 for id,s in pairs(g.summons.units) do
  local key="S"..id;seen[key]=true
  if not self.objects[key] then local model=Factory.spawn("Sentinel",self.Summons,CFrame.identity,.72);group(model,"PFSummons");self.objects[key]={model=model} end
  self.objects[key].model:PivotTo(CFrame.new(self:position(s.x,s.z,0))*CFrame.Angles(0,math.pi,0))
 end
 for key,v in pairs(self.objects) do if not seen[key] then v.model:Destroy();self.objects[key]=nil end end
end
function World:safeCFrame()
 local g=self.g;local mid=math.floor(g.grid.n/2)
 for radius=0,g.grid.n do for dx=-radius,radius do
  local x,z=mid+dx,g.grid.n-3-radius
  if g.grid:available(x,z) and not g.grid:isMarker(x,z) and not g.grid.walls[g.grid:key(x,z)] and not g.grid.towers[g.grid:key(x,z)] then return CFrame.new(self:position(x,z,5)) end
 end end
 return CFrame.new(0,5,g.grid.n*g.config.CellSize/2+10)
end
return World
