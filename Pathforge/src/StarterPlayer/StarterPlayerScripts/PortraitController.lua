-- Existing native character models remain the inventory/hotbar portraits.
local RS=game:GetService("ReplicatedStorage")
local Definitions=require(RS.Shared.ModelDefinitions)
local P={}
function P.crate(parent,pos,size)
 local frame=Instance.new("ViewportFrame");frame.Name="RecruitmentChest";frame.Position=pos;frame.Size=size;frame.BackgroundTransparency=1;frame.Active=false;frame.Ambient=Color3.fromRGB(195,205,225);frame.LightColor=Color3.new(1,1,1);frame.Parent=parent
 local world=Instance.new("WorldModel");world.Parent=frame
 local function block(name,p,s,color)
  local part=Instance.new("Part");part.Name=name;part.Anchored=true;part.CanCollide=false;part.Size=Vector3.new(table.unpack(s));part.Position=Vector3.new(table.unpack(p));part.Color=Color3.fromRGB(table.unpack(color));part.Material=Enum.Material.SmoothPlastic;part.Parent=world
 end
 block("Chest body",{0,1.2,0},{4.5,2.4,2.8},{30,60,103});block("Chest lid",{0,2.5,0},{4.7,.6,3},{45,78,125})
 for _,x in ipairs({-1.8,1.8}) do block("Gold band",{x,1.5,0},{.32,3.1,3.12},{222,176,75}) end
 block("Gold clasp",{0,1.6,-1.49},{.6,.9,.18},{239,196,95});block("Lock",{0,1.6,-1.61},{.16,.3,.06},{35,38,48})
 block("Stone pedestal",{0,-.35,0},{5.8,.7,4.7},{83,101,123})
 local camera=Instance.new("Camera");camera.CFrame=CFrame.lookAt(Vector3.new(6,5,-9),Vector3.new(0,1.1,0));camera.FieldOfView=38;camera.Parent=frame;frame.CurrentCamera=camera;return frame
end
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
 local low,high,left,right=math.huge,-math.huge,math.huge,-math.huge
 for _,d in ipairs(Definitions[kind].parts) do low=math.min(low,d.p[2]-d.s[2]/2);high=math.max(high,d.p[2]+d.s[2]/2);left=math.min(left,d.p[1]-d.s[1]/2);right=math.max(right,d.p[1]+d.s[1]/2) end
 local aspect=math.max(.5,size.X.Offset/math.max(1,size.Y.Offset));local height=math.max(high-low,(right-left)/aspect)
 local target=Vector3.new(0,(low+high)/2,0);local distance=height/(2*math.tan(math.rad(20)))*1.2
 local camera=Instance.new("Camera");camera.CFrame=CFrame.lookAt(target+Vector3.new(.45,.24,-1).Unit*distance,target);camera.FieldOfView=40;camera.Parent=frame;frame.CurrentCamera=camera
 return frame
end
return P
