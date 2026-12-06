-- All art is native geometry. No MeshIds, asset downloads, plugins or HTTP required.
local Definitions=require(script.Parent.Parent.Parent.ReplicatedStorage.Shared.ModelDefinitions)
local Factory={}
function Factory.create(kind,parent)
 local data=assert(Definitions[kind],"Unknown model: "..tostring(kind))
 local model=Instance.new("Model");model.Name=kind
 local root=Instance.new("Part");root.Name="Root";root.Size=Vector3.new(.1,.1,.1);root.Transparency=1
 root.Anchored=true;root.CanCollide=false;root.CanQuery=false;root.CanTouch=false;root.CastShadow=false;root.Parent=model;model.PrimaryPart=root
 for _,d in ipairs(data.parts) do
  local p=Instance.new(d.shape=="Wedge" and "WedgePart" or "Part");p.Name=d.n;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
  p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
  p.Color=Color3.new(table.unpack(d.c));p.Material=Enum.Material[d.m];p.CastShadow=d.m~="Neon"
  local size=Vector3.new(table.unpack(d.s));local angles=d.r
  local cf=CFrame.new(table.unpack(d.p))*CFrame.Angles(math.rad(angles[1]),math.rad(angles[2]),math.rad(angles[3]))
  if d.shape=="Cylinder" then p.Shape=Enum.PartType.Cylinder;p.Size=Vector3.new(size.Y,size.X,size.Z);cf*=CFrame.Angles(0,0,math.pi/2)
  else if d.shape~="Wedge" then p.Shape=d.shape=="Ball" and Enum.PartType.Ball or Enum.PartType.Block end;p.Size=size end
  p.CFrame=cf;p.Parent=model
 end
 model:SetAttribute("ModelVersion",8);model:SetAttribute("Role",data.role);model.Parent=parent
 return model
end
function Factory.spawn(kind,parent,cf,scale)
 local library=game:GetService("ServerStorage"):FindFirstChild("PathforgeModels")
 local prefab=library and library:FindFirstChild(kind)
 local model=if prefab then prefab:Clone() else Factory.create(kind,nil)
 model:SetAttribute("ModelVersion",8);model:SetAttribute("ArtKind",kind);model:SetAttribute("Role",Definitions[kind].role);model.Parent=parent
 if scale and scale~=1 then model:ScaleTo(scale) end
 model:PivotTo(cf);return model
end
local function piece(model,name,size,pos,color)
 local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=CFrame.new(pos);p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Color=color;p.Material=Enum.Material.Slate;p.Parent=model;return p
end
function Factory.wall(parent,mask,mounted)
 local model=Instance.new("Model");model.Name="CastleWall"
 local root=piece(model,"Root",Vector3.new(.1,.1,.1),Vector3.zero,Color3.new());root.Transparency=1;model.PrimaryPart=root
 local stone=Color3.fromRGB(143,154,154);local trim=Color3.fromRGB(190,199,190)
 piece(model,"Castle pier",Vector3.new(2.45,4.5,2.45),Vector3.new(0,2.25,0),stone)
 for i,d in ipairs({{0,-1},{1,0},{0,1},{-1,0}}) do
  if math.floor(mask/2^(i-1))%2==1 then
   local side=i==2 or i==4
   piece(model,"Connecting curtain",side and Vector3.new(2,4.25,2.15) or Vector3.new(2.15,4.25,2),Vector3.new(d[1]*1.0,2.13,d[2]*1.0),stone)
  end
 end
 piece(model,"Mount platform",Vector3.new(3.85,.25,3.85),Vector3.new(0,4.875,0),mounted and Color3.fromRGB(111,132,143) or trim)
 for x=-1,1,2 do for z=-1,1,2 do piece(model,"Crenellation",Vector3.new(.65,.60,.65),Vector3.new(x*1.45,4.6,z*1.45),trim) end end
 model:SetAttribute("ArtKind","Wall");model.Parent=parent;return model
end
function Factory.supply(kind,parent,paired)
 local model=Instance.new("Model");model.Name=kind
 local root=piece(model,"Root",Vector3.new(.1,.1,.1),Vector3.zero,Color3.new());root.Transparency=1;model.PrimaryPart=root
 local metal=Color3.fromRGB(137,153,166);local wood=Color3.fromRGB(121,91,63);local blue=Color3.fromRGB(90,167,219)
 if kind=="Gate" then
  for _,x in ipairs({-1.6,1.6}) do piece(model,"Gate pillar",Vector3.new(.5,4.2,.6),Vector3.new(x,2.1,0),metal) end
  piece(model,"Gate lintel",Vector3.new(3.7,.5,.6),Vector3.new(0,4.3,0),wood)
  local field=piece(model,"Allied passage",Vector3.new(2.7,3.8,.12),Vector3.new(0,1.9,0),blue);field.Transparency=.75
 elseif kind=="Spikes" then
  piece(model,"Trap plate",Vector3.new(3.4,.15,3.4),Vector3.new(0,.08,0),wood)
  for _,x in ipairs({-1,0,1}) do for _,z in ipairs({-1,0,1}) do local spike=Instance.new("WedgePart");spike.Name="Spike";spike.Size=Vector3.new(.35,.8,.6);spike.CFrame=CFrame.new(x,.5,z);spike.Color=metal;spike.Anchored=true;spike.CanCollide=false;spike.Parent=model end end
 elseif kind=="Teleporter" then
  piece(model,"Portal base",Vector3.new(3.6,.22,3.6),Vector3.new(0,.11,0),metal)
  local p=piece(model,paired and "Linked rune" or "Unpaired rune",Vector3.new(2.8,.08,2.8),Vector3.new(0,.27,0),paired and blue or Color3.fromRGB(106,113,119));p.Material=Enum.Material.Neon
  for _,x in ipairs({-1.6,1.6}) do piece(model,"Portal edge",Vector3.new(.25,1.1,3.5),Vector3.new(x,.6,0),metal) end
 elseif kind=="Road" then
  piece(model,"Road bed",Vector3.new(3.9,.08,3.9),Vector3.new(0,.04,0),Color3.fromRGB(149,142,124))
  for _,z in ipairs({-.9,0,.9}) do piece(model,"Road stone",Vector3.new(3.5,.05,.70),Vector3.new(0,.10,z),Color3.fromRGB(179,177,163)) end
 end
 model.Parent=parent;return model
end
function Factory.evolve(model,t)
 if t.kind~="Brawler" then return end
 local tier=math.min(4,math.floor(t.level/5));model:SetAttribute("EvolutionTier",tier)
 local cf=model.PrimaryPart.CFrame
 for stage=1,tier do
  local color=stage==4 and Color3.fromRGB(250,209,111) or Color3.fromRGB(151,172,184)
  for _,side in ipairs({-1,1}) do
   local p=piece(model,"Evolution armour",Vector3.new(.20,.16,.65),Vector3.new(side*1.20,.85+stage*.19,-.38),color)
   p.CFrame=cf*p.CFrame
  end
 end
 if tier>=2 then for _,side in ipairs({-1,1}) do
  local p=piece(model,"Veteran pauldron",Vector3.new(.80,.25,1.15),Vector3.new(side*.78,2.15,0),Color3.fromRGB(151,172,184));p.CFrame=cf*p.CFrame
 end end
 if tier>=3 then local p=piece(model,"Champion crest",Vector3.new(.25,.50,.80),Vector3.new(0,3.18,0),Color3.fromRGB(250,209,111));p.CFrame=cf*p.CFrame end
 if tier>=4 then
  local mast=piece(model,"Royal standard mast",Vector3.new(.08,1.75,.08),Vector3.new(1.25,3.45,.70),Color3.fromRGB(151,172,184));mast.CFrame=cf*mast.CFrame
  local flag=piece(model,"Royal standard",Vector3.new(.60,1,.10),Vector3.new(.98,3.7,.70),Color3.fromRGB(231,130,48));flag.CFrame=cf*flag.CFrame
 end
 local armour=t.upgrades.Armour or 0;local damage=t.upgrades.Damage or 0
 if armour>0 then for _,side in ipairs({-1,1}) do
  local p=piece(model,"Armour investment",Vector3.new(.38,.35,.90),Vector3.new(side*.78,2.10,0),Color3.fromRGB(135,153,172));p.CFrame=cf*p.CFrame
 end end
 if damage>0 then
  local p=piece(model,"Damage sigil",Vector3.new(.15,.50,.10),Vector3.new(0,1.60,-.60),Color3.fromRGB(255,191,83));p.Material=Enum.Material.Neon;p.CFrame=cf*p.CFrame
 end
end
return Factory
