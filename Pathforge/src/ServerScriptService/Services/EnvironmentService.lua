-- Cosmetic world geometry only. Never inserted into the navigation grid.
local E={}
local Decor=require(script.Parent.DecorFactory)
local function block(parent,name,size,position,color)
 local p=Instance.new("Part");p.Name=name;p.Size=size;p.Position=position;p.Color=color;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Material=Enum.Material.SmoothPlastic;p.Parent=parent;return p
end
function E.build(w)
 local size=w.g.config.GridSize*w.g.config.CellSize;local half=size/2
 local decor=Instance.new("Folder");decor.Name="Scenery";decor.Parent=w.root
 local rng=Random.new(8241)
 for x=1,8 do for z=1,8 do
  local green=rng:NextInteger(-6,6)
  local tile=block(w.Map,"Meadow",Vector3.new(size/8,.035,size/8),Vector3.new(-half+(x-.5)*size/8,.023,-half+(z-.5)*size/8),Color3.fromRGB(91+green,139+green,70+green));tile.Material=Enum.Material.Grass
 end end
 local function tree(x,z)
  local anchor=Decor.anchor(decor,x>0 and "TerrainPine" or "TerrainTree",CFrame.new(x,0,z))
  block(anchor,"Timber",Vector3.new(1.4,4,1.4),Vector3.new(x,2,z),Color3.fromRGB(97,68,43))
  for i=1,2 do local crown=block(anchor,"Tree crown",Vector3.new(5.5-i,5-i,5.5-i),Vector3.new(x,4+i*1.5,z),Color3.fromRGB(51+i*11,103+i*9,56));crown.Shape=Enum.PartType.Ball end
 end
 for i=0,15 do
  local z=-half+i*size/15
  for _,side in ipairs({-1,1}) do
   local rock=block(decor,"Rocky island edge",Vector3.new(6,rng:NextNumber(3,6),8),Vector3.new(side*(half+3),-1,z),Color3.fromRGB(113,122,112));rock.Orientation=Vector3.new(0,rng:NextNumber(-12,12),rng:NextNumber(-8,8));rock.Material=Enum.Material.Slate
   if i%2==0 then tree(side*(half+11),z) end
  end
 end
 for i=-7,7 do
  local rock=block(decor,"North rock ledge",Vector3.new(12,5,7),Vector3.new(i*11,-1,-half-4),Color3.fromRGB(118,126,115));rock.Material=Enum.Material.Slate
 end
 local lane=block(w.Map,"Village lane",Vector3.new(size-8,.05,8),Vector3.new(0,.045,half+5),Color3.fromRGB(151,137,108));lane.Material=Enum.Material.Cobblestone
 for i,kind in ipairs({"VillageHouse","VillageMarket","VillageTower"}) do Decor.building(decor,kind,Vector3.new((i-2)*22,0,half+19)) end
 for _,station in pairs(w.g.config.Stations) do
  local x=w:position(station.x,station.z,0).X
  for _,dx in ipairs({-6,6}) do
   block(decor,"Village lamp post",Vector3.new(.35,3.5,.35),Vector3.new(x+dx,1.75,half+2),Color3.fromRGB(88,67,48))
   local lantern=block(decor,"Lantern",Vector3.new(.65,.75,.65),Vector3.new(x+dx,3.55,half+2),Color3.fromRGB(245,203,121));lantern.Material=Enum.Material.Neon
   local bush=block(decor,"Bush",Vector3.new(3,1.7,2),Vector3.new(x+dx,.85,half+12),Color3.fromRGB(65,115,57));bush.Shape=Enum.PartType.Ball
  end
 end
 local boundary=Instance.new("Model");boundary.Name="FortifiedBoundary";boundary.Parent=decor
 local root=block(boundary,"Root",Vector3.new(.1,.1,.1),Vector3.zero,Color3.new());root.Transparency=1;boundary.PrimaryPart=root
 for i=0,31 do block(boundary,"Castle merlon",Vector3.new(2.8,1.8,4),Vector3.new(-half+(i+.5)*size/32,9.3,0),Color3.fromRGB(170,179,157)) end
 for _,side in ipairs({-1,1}) do
  block(boundary,"Boundary tower",Vector3.new(6,12,6),Vector3.new(side*(half-3),6,0),Color3.fromRGB(137,151,143))
  block(boundary,"Boundary cap",Vector3.new(7,.7,7),Vector3.new(side*(half-3),12,0),Color3.fromRGB(193,194,170))
 end
 w.boundaryDecor=boundary
 local lighting=game:GetService("Lighting");lighting.ClockTime=14.3;lighting.Brightness=2.3;lighting.Ambient=Color3.fromRGB(143,153,161);lighting.OutdoorAmbient=Color3.fromRGB(165,177,170)
 local atmosphere=lighting:FindFirstChild("PathforgeAtmosphere") or Instance.new("Atmosphere");atmosphere.Name="PathforgeAtmosphere";atmosphere.Density=.18;atmosphere.Haze=.6;atmosphere.Color=Color3.fromRGB(205,224,223);atmosphere.Parent=lighting
 local correction=lighting:FindFirstChild("PathforgeColor") or Instance.new("ColorCorrectionEffect");correction.Name="PathforgeColor";correction.Saturation=.12;correction.Contrast=.05;correction.Parent=lighting
end
return E
