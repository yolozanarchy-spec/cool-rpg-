-- Roblox adapter. The simulation never reads Parts as authoritative state.
local Factory=require(script.Parent.ModelFactory)
local World={};World.__index=World
local function part(parent,name,size,position,color)
 local p=Instance.new("Part");p.Name=name;p.Anchored=true;p.CanCollide=false;p.Size=size;p.Position=position;p.Color=color;p.Material=Enum.Material.SmoothPlastic;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=parent;return p
end
local function label(p,text,color)
 local gui=Instance.new("BillboardGui");gui.Name="Label";gui.Size=UDim2.fromOffset(145,36);gui.StudsOffset=Vector3.new(0,5.5,0);gui.MaxDistance=250;gui.AlwaysOnTop=true;gui.Parent=p
 local t=Instance.new("TextLabel");t.BackgroundTransparency=1;t.Size=UDim2.fromScale(1,1);t.Font=Enum.Font.GothamBold;t.TextSize=12;t.TextColor3=color;t.TextStrokeTransparency=.35;t.Text=text;t.Parent=gui;return t
end
function World.new(g)
 local self=setmetatable({g=g,objects={}},World)
 local old=workspace:FindFirstChild("Pathforge");if old then old:Destroy() end
 local showcase=workspace:FindFirstChild("ModelShowcase");if showcase then showcase:Destroy() end
 self.root=Instance.new("Folder");self.root.Name="Pathforge";self.root.Parent=workspace
 for _,name in ipairs({"Map","Towers","Walls","Enemies","Summons"}) do local f=Instance.new("Folder");f.Name=name;f.Parent=self.root;self[name]=f end
 local config=g.config;local size=config.GridSize*config.CellSize
 local floor=part(self.Map,"Battlefield",Vector3.new(size,1,size),Vector3.new(0,-.5,0),Color3.fromRGB(59,72,65));floor.CanCollide=true;floor.Material=Enum.Material.Slate
 for i=0,config.GridSize do
  local offset=-size/2+i*config.CellSize
  local col=if i%5==0 then Color3.fromRGB(105,125,105) else Color3.fromRGB(76,94,81)
  part(self.Map,"Grid",Vector3.new(.045,.025,size),Vector3.new(offset,.02,0),col)
  part(self.Map,"Grid",Vector3.new(size,.025,.045),Vector3.new(0,.02,offset),col)
 end
 self.boundary=part(self.Map,"BlockedBoundary",Vector3.new(size,9,4),Vector3.new(0,4.5,-size/2+2),Color3.fromRGB(38,48,48));self.boundary.CanCollide=true
 self.spawn=Factory.spawn("SpawnPad",self.Map,CFrame.identity);label(self.spawn.PrimaryPart,"ENEMY ENTRY",Color3.fromRGB(255,190,138))
 self.goal=Factory.spawn("Core",self.Map,CFrame.identity);local coreText=label(self.goal.PrimaryPart,"BASTION CORE",Color3.fromRGB(175,255,232));coreText.Parent.StudsOffset=Vector3.new(0,7,0)
 for _,side in ipairs({"North","South","East","West"}) do for _,position in ipairs({10,20,30}) do
  local x=if side=="West" then 1 elseif side=="East" then config.GridSize else position
  local z=if side=="North" then 1 elseif side=="South" then config.GridSize else position
  local p=part(self.Map,"EntryPad",Vector3.new(3.4,.08,3.4),self:position(x,z,.08),Color3.fromRGB(158,111,77));p.Transparency=.35
 end end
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
  v.text.Text=t.kind.."  Lv."..t.level.."  "..math.ceil(t.hp).." HP"..(t.wall and "  [SHIELDED]" or "")
 end
 for id,e in pairs(g.enemies.units) do
  local key="E"..id;seen[key]=true;local v=self.objects[key]
  if not v then
   local model=Factory.spawn(e.kind,self.Enemies,CFrame.new(self:position(e.x,e.z,0)),e.boss and 1.8 or 1)
   v={model=model,text=label(model.PrimaryPart,"",Color3.new(1,1,1)),lastX=e.x,lastZ=e.z,angle=0};self.objects[key]=v
  end
  local dx,dz=e.x-v.lastX,e.z-v.lastZ
  if dx*dx+dz*dz>.00001 then v.angle=math.atan2(-dx,-dz) end
  v.model:PivotTo(CFrame.new(self:position(e.x,e.z,0))*CFrame.Angles(0,v.angle,0));v.lastX=e.x;v.lastZ=e.z
  v.text.Text=(e.boss and "SIEGE " or "")..e.kind.."  "..math.ceil(e.hp).."  "..(e.targetID and "ATTACK" or e.mode)
 end
 for id,s in pairs(g.summons.units) do
  local key="S"..id;seen[key]=true
  if not self.objects[key] then self.objects[key]={model=Factory.spawn("Sentinel",self.Summons,CFrame.identity,.72)} end
  self.objects[key].model:PivotTo(CFrame.new(self:position(s.x,s.z,0))*CFrame.Angles(0,math.pi,0))
 end
 for key,v in pairs(self.objects) do if not seen[key] then v.model:Destroy();self.objects[key]=nil end end
end
return World
