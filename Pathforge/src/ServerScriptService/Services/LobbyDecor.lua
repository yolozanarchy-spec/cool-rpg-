-- Shared native scenery: castle plaza, distinct stations and a central Core.
-- Decorative parts never block a pad, prompt, avatar or server travel destination.
local Factory=require(script.Parent.ModelFactory)
local Hub=require(script.Parent.Parent.Parent.ReplicatedStorage.Shared.HubRules)
local Decor=require(script.Parent.DecorFactory)
local D={}
local stone=Color3.fromRGB(126,144,162);local trim=Color3.fromRGB(180,190,193)
local navy=Color3.fromRGB(34,65,105);local gold=Color3.fromRGB(224,176,75)
local wood=Color3.fromRGB(101,74,51);local purple=Color3.fromRGB(153,83,221)
function D.build(parent)
 local folder=Instance.new("Folder");folder.Name="CastlePlaza";folder.Parent=parent
 local function part(name,size,cf,color,material)
  local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=material or Enum.Material.SmoothPlastic;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Parent=folder;return p
 end
 local function block(name,size,pos,color,material) return part(name,size,CFrame.new(pos),color,material) end
 local function cylinder(name,diameter,height,pos,color)
  local p=part(name,Vector3.new(height,diameter,diameter),CFrame.new(pos)*CFrame.Angles(0,0,math.pi/2),color,Enum.Material.Slate);p.Shape=Enum.PartType.Cylinder;return p
 end
 local function banner(cf)
  part("Blue royal banner",Vector3.new(3.2,6,.18),cf,navy)
  part("Gold banner trim",Vector3.new(3.3,.25,.23),cf*CFrame.new(0,2.9,0),gold)
  for _,x in ipairs({-.65,0,.65}) do part("Crown prong",Vector3.new(.38,.8,.24),cf*CFrame.new(x,.3,-.15),gold) end
  part("Crown base",Vector3.new(1.8,.36,.24),cf*CFrame.new(0,-.25,-.15),gold)
 end
 local function brazier(x,z)
  block("Brazier stand",Vector3.new(.55,2.4,.55),Vector3.new(x,1.2,z),wood)
  cylinder("Brazier bowl",1.7,.5,Vector3.new(x,2.5,z),gold)
  local fire=block("Warm lantern",Vector3.new(.8,1.25,.8),Vector3.new(x,3.2,z),Color3.fromRGB(255,190,84),Enum.Material.Neon)
  local light=Instance.new("PointLight");light.Color=fire.Color;light.Range=13;light.Brightness=.8;light.Shadows=false;light.Parent=fire
 end
 -- A circular stone plaza inside the original walkable island.
 cylinder("Circular courtyard",40,.16,Vector3.new(0,.14,281),stone)
 cylinder("Plaza inlay",31,.06,Vector3.new(0,.25,281),trim)
 cylinder("Core gold ring",14,.45,Vector3.new(0,.3,281),gold)
 cylinder("Core stone pedestal",12,1.1,Vector3.new(0,.65,281),stone)
 Factory.spawn("Core",folder,CFrame.new(0,1.2,281),1.05)
 for _,angle in ipairs({0,90,180,270}) do
  local cf=CFrame.new(0,.29,281)*CFrame.Angles(0,math.rad(angle),0)
  for i=1,3 do part("Courtyard inlay",Vector3.new(2.6,.035,2),cf*CFrame.new(0,0,-10-i*3.4),i==3 and gold or trim) end
 end
 -- Portal arch sits behind, rather than on top of, the existing queue pads.
 for i=0,10 do
  local a=math.pi*i/10;local x,y=math.cos(a)*9,9+math.sin(a)*9
  part("Portal arch voussoir",Vector3.new(3.1,2.5,3),CFrame.new(x,y,230)*CFrame.Angles(0,0,a-math.pi/2),trim,Enum.Material.Slate)
 end
 for _,x in ipairs({-9,9}) do block("Portal pillar",Vector3.new(3,9,3),Vector3.new(x,4.5,230),stone,Enum.Material.Slate) end
 local portal=part("Blue battle portal",Vector3.new(.2,15,15),CFrame.new(0,8,230)*CFrame.Angles(0,math.pi/2,0),Color3.fromRGB(59,143,244),Enum.Material.Neon);portal.Shape=Enum.PartType.Cylinder;portal.Transparency=.28
 for _,x in ipairs({-14,14}) do banner(CFrame.new(x,8,232));brazier(x,249) end
 -- Castle silhouettes behind the arena entrance, with repeated simple masonry.
 for _,x in ipairs({-48,-19,19,48}) do
  block("Castle tower",Vector3.new(10,20,10),Vector3.new(x,8,220),stone,Enum.Material.Slate)
  block("Castle tower cornice",Vector3.new(11,1,11),Vector3.new(x,18,220),trim)
  for _,dx in ipairs({-4,0,4}) do block("Castle merlon",Vector3.new(2.2,2.2,10),Vector3.new(x+dx,19.5,220),trim) end
  banner(CFrame.new(x,11,225.1))
 end
 local function house(key)
  local d=Hub.Stations[key];local at=Vector3.new(d.x,0,d.z)
  local cf=CFrame.lookAt(at,Vector3.new(0,0,281))
  local function localPart(name,size,pos,color) return part(name,size,cf*CFrame.new(pos),color) end
  localPart(key.." stone terrace",Vector3.new(19,.6,19),Vector3.new(0,.3,5),stone)
  localPart(key.." timber hall",Vector3.new(15,7,10),Vector3.new(0,4.1,7),wood)
  for _,x in ipairs({-7,7}) do for _,z in ipairs({2,12}) do localPart("Hall stone column",Vector3.new(1.1,8,1.1),Vector3.new(x,4.4,z),trim) end end
  for _,side in ipairs({-1,1}) do part("Blue slate roof",Vector3.new(9,.65,13),cf*CFrame.new(side*3.8,9.1,7)*CFrame.Angles(0,0,-side*.45),navy,Enum.Material.Slate) end
  localPart("Golden roof ridge",Vector3.new(.6,.6,14),Vector3.new(0,11,7),gold)
  localPart("Dark entrance",Vector3.new(4.1,5.4,.15),Vector3.new(0,3.3,1.93),navy)
  for _,x in ipairs({-4.8,4.8}) do localPart("Warm hall window",Vector3.new(1.5,2,.16),Vector3.new(x,5,1.88),Color3.fromRGB(233,183,90)) end
  for _,x in ipairs({-5.5,5.5}) do banner(cf*CFrame.new(x,5,-.1)) end
  if key=="Recruit" then
   for i=-3,3 do localPart("Striped market awning",Vector3.new(2.4,.25,5),Vector3.new(i*2.35,6.9,-1),i%2==0 and navy or trim) end
   localPart("Recruitment chest",Vector3.new(5,2.6,3),Vector3.new(0,3,-1),navy)
   localPart("Chest lid",Vector3.new(5.2,.7,3.2),Vector3.new(0,4.6,-1),gold)
   for _,x in ipairs({-2,2}) do localPart("Chest gold band",Vector3.new(.35,3.2,3.3),Vector3.new(x,3.5,-1),gold) end
  else
   Factory.spawn("Brawler",folder,cf*CFrame.new(0,2,0),1.35)
  end
 end
 house("Inventory");house("Recruit")
 -- The Shrine has a separate silhouette and purple crystal, keeping its actual desk.
 local m=Hub.Stations.Mutation
 cylinder("Shrine terrace",18,.6,Vector3.new(m.x,.3,m.z),stone)
 for _,x in ipairs({-6,6}) do for _,z in ipairs({-6,6}) do block("Shrine column",Vector3.new(1.5,9,1.5),Vector3.new(m.x+x,4.8,m.z+z),trim) end end
 block("Shrine lintel",Vector3.new(15,1.5,15),Vector3.new(m.x,9.5,m.z),navy)
 local crystal=Factory.spawn("Core",folder,CFrame.new(m.x,.7,m.z),.9)
 for _,p in ipairs(crystal:GetDescendants()) do if p:IsA("BasePart") and p.Material==Enum.Material.Neon then p.Color=purple end end
 banner(CFrame.new(m.x-6,6,m.z-6.9));banner(CFrame.new(m.x+6,6,m.z-6.9))
 brazier(-32,291);brazier(32,291);brazier(-9,310);brazier(9,310)
 -- Grassy ledges, sparse trees and waterfalls suggest a floating castle island.
 for i=0,9 do for _,side in ipairs({-1,1}) do
  local x,z=side*67,223+i*12
  block("Floating island cliff",Vector3.new(9,12+(i%3)*2,11),Vector3.new(x,-6,z),Color3.fromRGB(88,109,129),Enum.Material.Slate)
  if i%3==0 then
   local tree=Decor.anchor(folder,side>0 and "TerrainPine" or "TerrainTree",CFrame.new(side*59,0,z))
   local leaf=part("Fallback tree",Vector3.new(4,6,4),CFrame.new(side*59,3,z),Color3.fromRGB(62,111,76));leaf.Shape=Enum.PartType.Ball;leaf.Parent=tree
  end
 end end
 for _,x in ipairs({-70,70}) do local water=block("Island waterfall",Vector3.new(.35,22,4),Vector3.new(x,-10,302),Color3.fromRGB(80,172,222),Enum.Material.Glass);water.Transparency=.25 end
 local lighting=game:GetService("Lighting");lighting.ClockTime=14.2;lighting.Brightness=2.1;lighting.Ambient=Color3.fromRGB(135,151,174);lighting.OutdoorAmbient=Color3.fromRGB(165,183,199)
end
return D
