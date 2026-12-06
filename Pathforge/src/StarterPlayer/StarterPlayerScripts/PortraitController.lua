-- Small source-derived tower portraits; no external icon/texture dependencies.
local RS=game:GetService("ReplicatedStorage")
local Definitions=require(RS.Shared.ModelDefinitions)
local P={}
function P.add(parent,kind,pos,size)
 local frame=Instance.new("ViewportFrame");frame.Name="TowerPortrait";frame.Position=pos;frame.Size=size;frame.BackgroundTransparency=1;frame.Active=false;frame.Ambient=Color3.fromRGB(200,210,205);frame.LightColor=Color3.new(1,1,1);frame.Parent=parent
 local world=Instance.new("WorldModel");world.Parent=frame
 for _,d in ipairs(Definitions[kind].parts) do
  local p=Instance.new(d.shape=="Wedge" and "WedgePart" or "Part");p.Name=d.n;p.Anchored=true;p.CanCollide=false;p.Color=Color3.new(table.unpack(d.c));p.Material=Enum.Material[d.m]
  local s=d.s;local r=d.r;local cf=CFrame.new(table.unpack(d.p))*CFrame.Angles(math.rad(r[1]),math.rad(r[2]),math.rad(r[3]))
  if d.shape=="Cylinder" then p.Shape=Enum.PartType.Cylinder;p.Size=Vector3.new(s[2],s[1],s[3]);cf*=CFrame.Angles(0,0,math.pi/2)
  else p.Size=Vector3.new(table.unpack(s));if d.shape~="Wedge" then p.Shape=d.shape=="Ball" and Enum.PartType.Ball or Enum.PartType.Block end end
  p.CFrame=cf;p.Parent=world
 end
 local camera=Instance.new("Camera");camera.CFrame=CFrame.lookAt(Vector3.new(4,4.5,-7),Vector3.new(0,2,0));camera.FieldOfView=42;camera.Parent=frame;frame.CurrentCamera=camera
 return frame
end
return P
