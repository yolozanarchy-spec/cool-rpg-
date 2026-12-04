-- Roblox adapter. The simulation never reads Parts as authoritative state.
local World={};World.__index=World
local function part(parent,name,size,position,color)
 local p=Instance.new("Part");p.Name=name;p.Anchored=true;p.CanCollide=false;p.Size=size;p.Position=position;p.Color=color;p.Material=Enum.Material.SmoothPlastic;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=parent;return p
end
local function label(p,text,color)
 local gui=Instance.new("BillboardGui");gui.Name="Label";gui.Size=UDim2.fromOffset(145,36);gui.StudsOffset=Vector3.new(0,4,0);gui.MaxDistance=250;gui.AlwaysOnTop=true;gui.Parent=p
 local t=Instance.new("TextLabel");t.BackgroundTransparency=1;t.Size=UDim2.fromScale(1,1);t.Font=Enum.Font.GothamBold;t.TextSize=12;t.TextColor3=color;t.TextStrokeTransparency=.35;t.Text=text;t.Parent=gui;return t
end
function World.new(g)
 local self=setmetatable({g=g,objects={}},World)
 local old=workspace:FindFirstChild("Pathforge");if old then old:Destroy() end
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
 self.spawn=part(self.Map,"EnemyEntry",Vector3.new(3.7,.3,3.7),Vector3.zero,Color3.fromRGB(235,129,87));self.spawn.Material=Enum.Material.Neon;label(self.spawn,"ENEMY ENTRY",Color3.fromRGB(255,190,138))
 self.goal=part(self.Map,"Core",Vector3.new(3.5,7,3.5),Vector3.zero,Color3.fromRGB(97,216,197));self.goal.Material=Enum.Material.Neon;label(self.goal,"BASTION CORE",Color3.fromRGB(175,255,232))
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
 local model=Instance.new("Model");model.Name=t.kind.."_"..t.id;model.Parent=self.Towers
 local color=Color3.new(table.unpack(self.g.towerDefs[t.kind].Color));local y=if t.wall then 5 else 0
 local pos=self:position(t.x,t.z,y)
 local root=part(model,"Footing",Vector3.new(3.3,.6,3.3),pos+Vector3.new(0,.3,0),Color3.fromRGB(32,42,45));model.PrimaryPart=root
 local body=part(model,"Tower",Vector3.new(2.2,3,2.2),pos+Vector3.new(0,2,0),color)
 local cap=part(model,"Crown",Vector3.new(2.7,.6,2.7),pos+Vector3.new(0,3.8,0),color:Lerp(Color3.new(1,1,1),.18))
 if t.kind=="Sniper" then local barrel=part(model,"Barrel",Vector3.new(.5,.5,3),pos+Vector3.new(0,3,-1.4),Color3.fromRGB(30,43,50));barrel.CFrame=CFrame.new(pos+Vector3.new(0,3,0))*CFrame.Angles(0,math.rad(t.rotation),0)*CFrame.new(0,0,-1.4)
 elseif t.kind=="Summoner" then cap.Shape=Enum.PartType.Ball;cap.Size=Vector3.new(1.7,1.7,1.7);cap.Material=Enum.Material.Neon
 elseif t.kind=="Banker" then body.Material=Enum.Material.Metal
 elseif t.kind=="Engineer" then part(model,"RepairCross",Vector3.new(.6,.6,3),pos+Vector3.new(0,4,0),Color3.new(.85,1,.9)) end
 model:SetAttribute("GridX",t.x);model:SetAttribute("GridZ",t.z);model:SetAttribute("TowerID",t.id)
 local text=label(body,"",color:Lerp(Color3.new(1,1,1),.5));return {model=model,body=body,text=text,mounted=t.wall}
end
function World:sync()
 local g=self.g;local seen={}
 self.spawn.Position=self:position(g.grid.spawn.x,g.grid.spawn.z,.2);self.goal.Position=self:position(g.grid.goal.x,g.grid.goal.z,3.5)
 local side=g.grid.boundary;local size=g.grid.n*g.config.CellSize
 self.boundary.Size=if side=="North" or side=="South" then Vector3.new(size,9,4) else Vector3.new(4,9,size)
 self.boundary.Position=if side=="North" then Vector3.new(0,4.5,-size/2+2) elseif side=="South" then Vector3.new(0,4.5,size/2-2) elseif side=="East" then Vector3.new(size/2-2,4.5,0) else Vector3.new(-size/2+2,4.5,0)
 for _,w in pairs(g.grid.walls) do
  local key="W"..w.id;seen[key]=true
  if not self.objects[key] then self.objects[key]={model=part(self.Walls,"Wall",Vector3.new(3.85,5,3.85),self:position(w.x,w.z,2.5),Color3.fromRGB(131,147,144))} end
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
   local scale=e.boss and 1.8 or 1;local p=part(self.Enemies,e.kind,Vector3.new(2,2.5,2)*scale,self:position(e.x,e.z,1.5),Color3.new(table.unpack(g.enemyDefs[e.kind].Color)))
   if e.kind=="Runner" then p.Shape=Enum.PartType.Ball end
   v={model=p,text=label(p,"",Color3.new(1,1,1))};self.objects[key]=v
  end
  v.model.Position=self:position(e.x,e.z,e.boss and 2.3 or 1.5)
  v.text.Text=(e.boss and "SIEGE " or "")..e.kind.."  "..math.ceil(e.hp).."  "..(e.targetID and "ATTACK" or e.mode)
 end
 for id,s in pairs(g.summons.units) do
  local key="S"..id;seen[key]=true
  if not self.objects[key] then local p=part(self.Summons,"Sentinel",Vector3.new(1.4,2,1.4),Vector3.zero,Color3.fromRGB(161,116,224));p.Material=Enum.Material.Neon;self.objects[key]={model=p} end
  self.objects[key].model.Position=self:position(s.x,s.z,1.1)
 end
 for key,v in pairs(self.objects) do if not seen[key] then v.model:Destroy();self.objects[key]=nil end end
end
return World
