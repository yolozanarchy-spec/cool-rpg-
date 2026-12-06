-- Three physical platforms. Queue authority uses server-observed root positions.
local W={};W.__index=W
local function part(parent,name,size,pos,color)
 local p=Instance.new("Part");p.Name=name;p.Size=size;p.Position=pos;p.Color=color;p.Anchored=true;p.Material=Enum.Material.Slate;p.CanTouch=false;p.Parent=parent;return p
end
local function title(anchor,value,height)
 local b=Instance.new("BillboardGui");b.Size=UDim2.fromOffset(310,90);b.StudsOffset=Vector3.new(0,height or 6,0);b.AlwaysOnTop=true;b.MaxDistance=180;b.Parent=anchor
 local t=Instance.new("TextLabel");t.BackgroundTransparency=1;t.Size=UDim2.fromScale(1,1);t.Font=Enum.Font.GothamBold;t.TextSize=17;t.TextWrapped=true;t.TextColor3=Color3.fromRGB(250,230,176);t.TextStrokeTransparency=.25;t.Text=value;t.Parent=b;return t
end
function W.new()
 local old=workspace:FindFirstChild("PathforgeLobby");if old then old:Destroy() end
 local showcase=workspace:FindFirstChild("ModelShowcase");if showcase then showcase:Destroy() end
 local self=setmetatable({},W);self.root=Instance.new("Folder");self.root.Name="PathforgeLobby";self.root.Parent=workspace
 local physics=game:GetService("PhysicsService")
 for _,name in ipairs({"PFAvatar","PFTerrain","PFEnemies","PFSummons","PFTowers","PFDecor"}) do if not physics:IsCollisionGroupRegistered(name) then physics:RegisterCollisionGroup(name) end end
 for _,name in ipairs({"PFAvatar","PFEnemies","PFSummons","PFTowers","PFDecor"}) do physics:CollisionGroupSetCollidable("PFAvatar",name,false) end
 physics:CollisionGroupSetCollidable("PFAvatar","PFTerrain",true)
 local floor=part(self.root,"Lobby island",Vector3.new(116,3,78),Vector3.new(0,-1.5,260),Color3.fromRGB(76,121,78));floor.Material=Enum.Material.Grass
 local path=part(self.root,"Welcome avenue",Vector3.new(98,.12,10),Vector3.new(0,.06,275),Color3.fromRGB(151,141,114))
 title(path,"P A T H F O R G E\nChoose a portal. Forge your strategy.",12)
 self.pads={}
 local function pad(key,x,z,color,text,sx,sz)
  local base=part(self.root,key,Vector3.new(sx or 22,.8,sz or 22),Vector3.new(x,.4,z),color);base:SetAttribute("LobbyPad",key)
  local trim=part(self.root,key.." rune",Vector3.new((sx or 22)-2,.06,(sz or 22)-2),Vector3.new(x,.83,z),color:Lerp(Color3.new(1,1,1),.22));trim.Material=Enum.Material.Neon;trim.CanCollide=false
  self.pads[key]={x=x,z=z,sx=sx or 22,sz=sz or 22};if text then title(base,text,9) end;return base
 end
 pad("Solo",-36,246,Color3.fromRGB(70,157,117),"01 · SOLO DEFENSE\nStep on to begin normal waves")
 local siege=part(self.root,"Siege platform",Vector3.new(26,.5,24),Vector3.new(0,.25,246),Color3.fromRGB(108,108,116));title(siege,"02 · SIEGE DUEL\nFirst player sets the rules",13)
 pad("Attacker",-6.4,246,Color3.fromRGB(198,74,66),nil,12,22)
 pad("Defender",6.4,246,Color3.fromRGB(66,125,210),nil,12,22)
 title(siege,"RED · ATTACK      BLUE · DEFEND",6)
 pad("Inventory",36,246,Color3.fromRGB(147,109,195),"03 · COLLECTION WORKSHOP\nLoadout · crates · talent charts")
 local chest=part(self.root,"Collection chest",Vector3.new(6,3,4),Vector3.new(36,2,234),Color3.fromRGB(119,75,43));part(self.root,"Chest lid",Vector3.new(6.4,.5,4.4),Vector3.new(36,3.7,234),Color3.fromRGB(235,181,80))
 for _,x in ipairs({-53,53}) do for _,z in ipairs({229,250,278}) do
  part(self.root,"Gate post",Vector3.new(3,7,3),Vector3.new(x,3.5,z),Color3.fromRGB(133,149,144))
  local gem=part(self.root,"Lobby beacon",Vector3.new(1.6,1.6,1.6),Vector3.new(x,7.8,z),Color3.fromRGB(127,225,198));gem.Material=Enum.Material.Neon;gem.Orientation=Vector3.new(0,45,45)
 end end
 for _,p in ipairs(self.root:GetDescendants()) do if p:IsA("BasePart") then p.CollisionGroup="PFTerrain" end end
 return self
end
function W:spawn() return CFrame.new(0,5,283) end
function W:padAt(position)
 if math.abs(position.Y-3)>8 then return nil end
 for key,p in pairs(self.pads) do if math.abs(position.X-p.x)<p.sx*.5 and math.abs(position.Z-p.z)<p.sz*.5 then return key end end
 return nil
end
return W
