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
 model:SetAttribute("ModelVersion",2);model:SetAttribute("Role",data.role);model.Parent=parent
 return model
end
function Factory.spawn(kind,parent,cf,scale)
 local library=game:GetService("ServerStorage"):FindFirstChild("PathforgeModels")
 local prefab=library and library:FindFirstChild(kind)
 local model=if prefab then prefab:Clone() else Factory.create(kind,nil)
 model:SetAttribute("ModelVersion",2);model:SetAttribute("Role",Definitions[kind].role);model.Parent=parent
 if scale and scale~=1 then model:ScaleTo(scale) end
 model:PivotTo(cf);return model
end
return Factory
