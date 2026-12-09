-- Small plaza with physical signs and custom edge-of-screen proximity prompts.
local Hub=require(script.Parent.Parent.Parent.ReplicatedStorage.Shared.HubRules)
local Decor=require(script.Parent.DecorFactory)
local Presentation=require(script.Parent.LobbyDecor)
local W={};W.__index=W
local function part(parent,name,size,pos,color)
 local p=Instance.new("Part");p.Name=name;p.Size=size;p.Position=pos;p.Color=color;p.Anchored=true;p.Material=Enum.Material.SmoothPlastic;p.CanTouch=false;p.CanCollide=false;p.Parent=parent;return p
end
local stone=Color3.fromRGB(92,100,106);local light=Color3.fromRGB(152,157,153);local blue=Color3.fromRGB(74,112,153)
local function sign(parent,value,x,z,width)
 local post=part(parent,"Sign post",Vector3.new(.3,11,.3),Vector3.new(x,5.5,z),stone)
 local board=part(parent,value.." sign",Vector3.new(width or 11,2.4,.25),Vector3.new(x,11.5,z),Color3.fromRGB(16,32,52))
 board.CFrame=CFrame.lookAt(board.Position,Vector3.new(0,11.5,281))
 local surface=Instance.new("SurfaceGui");surface.Name="StationSign";surface.Face=Enum.NormalId.Front;surface.CanvasSize=Vector2.new(560,130);surface.Parent=board
 local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(1,1);t.BackgroundTransparency=1;t.Text=value;t.Font=Enum.Font.Garamond;t.TextSize=46;t.TextColor3=Color3.fromRGB(240,200,114);t.TextWrapped=true;t.Parent=surface
 local border=Instance.new("UIStroke");border.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;border.Color=Color3.fromRGB(225,177,76);border.Thickness=4;border.Parent=t
 return post
end
function W.new()
 local old=workspace:FindFirstChild("PathforgeLobby");if old then old:Destroy() end
 local showcase=workspace:FindFirstChild("ModelShowcase");if showcase then showcase:Destroy() end
 local self=setmetatable({pads={}},W);self.root=Instance.new("Folder");self.root.Name="PathforgeLobby";self.root.Parent=workspace
 local physics=game:GetService("PhysicsService")
 for _,name in ipairs({"PFAvatar","PFTerrain","PFEnemies","PFSummons","PFTowers","PFDecor"}) do if not physics:IsCollisionGroupRegistered(name) then physics:RegisterCollisionGroup(name) end end
 for _,name in ipairs({"PFAvatar","PFEnemies","PFSummons","PFTowers","PFDecor"}) do physics:CollisionGroupSetCollidable("PFAvatar",name,false) end
 physics:CollisionGroupSetCollidable("PFAvatar","PFTerrain",true)
 local floor=part(self.root,"Plaza island",Vector3.new(140,3,120),Vector3.new(0,-1.5,278),Color3.fromRGB(89,115,89));floor.Material=Enum.Material.Grass;floor.CanCollide=true
 part(self.root,"Central plaza",Vector3.new(44,.15,40),Vector3.new(0,.075,281),light)
 part(self.root,"North south path",Vector3.new(10,.16,94),Vector3.new(0,.08,279),light)
 part(self.root,"Station path",Vector3.new(104,.16,10),Vector3.new(0,.08,281),light)
 -- The screen header carries the brand; the central courtyard stays clear.
 -- Backdrops stay behind the existing desks, paths, pads and interaction signs.
 -- Station buildings are now authored around the actual interaction anchors.
 for i,x in ipairs({-59,-44,44,59}) do
  local tree=Decor.anchor(self.root,i%2==0 and "TerrainPine" or "TerrainTree",CFrame.new(x,0,239))
  local p=part(tree,"Fallback foliage",Vector3.new(4,6,4),Vector3.new(x,3,239),Color3.fromRGB(65,110,66));p.CanCollide=false;p.Shape=Enum.PartType.Ball
 end
 local function pad(key,x,z,color,sx,sz)
  local base=part(self.root,key.." pad",Vector3.new(sx,.6,sz),Vector3.new(x,.3,z),color);base:SetAttribute("LobbyPad",key)
  self.pads[key]={x=x,z=z,sx=sx,sz=sz};return base
 end
 pad("Solo",-25,239,Color3.fromRGB(70,137,94),18,17);sign(self.root,"SOLO DEFENSE",-25,228,16)
 pad("Attacker",-6,239,Color3.fromRGB(164,72,70),11,17);pad("Defender",6,239,blue,11,17)
 sign(self.root,"SIEGE: RED / BLUE",0,227,21)
 for key,d in pairs(Hub.Stations) do
  local base
  if key=="Battle" then
   base=part(self.root,"Battle portal arch",Vector3.new(1,1,1),Vector3.new(d.x,1.3,d.z),stone);base.Transparency=1;base.CanCollide=false
  elseif key=="Inventory" then
   base=part(self.root,"Loadout desk",Vector3.new(8,2,4),Vector3.new(d.x,1,d.z),stone)
   for _,x in ipairs({-2,0,2}) do part(self.root,"Display stand",Vector3.new(1.2,.6,1.2),Vector3.new(d.x+x,2.3,d.z),blue) end
  elseif key=="Mutation" then
   base=part(self.root,"Mutation table",Vector3.new(7,2,5),Vector3.new(d.x,1,d.z),stone)
   part(self.root,"Talent book",Vector3.new(2.2,.3,2.8),Vector3.new(d.x,2.2,d.z),Color3.fromRGB(113,99,143))
  elseif key=="Recruit" then
   base=part(self.root,"Recruitment counter",Vector3.new(10,2,4),Vector3.new(d.x,1,d.z),stone)
   part(self.root,"Crate",Vector3.new(3,2.2,2.5),Vector3.new(d.x,3.1,d.z),Color3.fromRGB(129,100,71))
   part(self.root,"Crate band",Vector3.new(3.05,.25,2.55),Vector3.new(d.x,3.2,d.z),light)
  else base=part(self.root,"Info stand",Vector3.new(6,2,3),Vector3.new(d.x,1,d.z),stone) end
  local p=Instance.new("ProximityPrompt");p.Name="HubInteraction";p.ActionText="Open "..d.name;p.ObjectText=d.name;p.KeyboardKeyCode=Enum.KeyCode.E;p.GamepadKeyCode=Enum.KeyCode.ButtonX;p.Style=Enum.ProximityPromptStyle.Custom;p.HoldDuration=0;p.MaxActivationDistance=d.range;p.RequiresLineOfSight=false;p.Exclusivity=Enum.ProximityPromptExclusivity.OneGlobally;p:SetAttribute("LobbyStation",key);p.Parent=base
  if key~="Battle" then local away=Vector3.new(d.x,0,d.z)-Vector3.new(0,0,281);local offset=away.Magnitude>0 and -away.Unit*6 or Vector3.zero;sign(self.root,d.name,d.x+offset.X,d.z+offset.Z,key=="Recruit" and 19 or 15) end
 end
 Presentation.build(self.root)
 for _,p in ipairs(self.root:GetDescendants()) do if p:IsA("BasePart") then p.CollisionGroup="PFTerrain" end end
 return self
end
function W:spawn() return CFrame.lookAt(Vector3.new(0,4,301),Vector3.new(0,4,281)) end
function W:padAt(position)
 if math.abs(position.Y-3)>8 then return nil end
 for key,p in pairs(self.pads) do if math.abs(position.X-p.x)<p.sx*.5 and math.abs(position.Z-p.z)<p.sz*.5 then return key end end
 return nil
end
return W
