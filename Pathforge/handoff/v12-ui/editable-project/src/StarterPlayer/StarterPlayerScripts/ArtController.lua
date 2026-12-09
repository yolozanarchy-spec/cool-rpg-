-- One bounded cosmetic loop. Never changes roots, health, hitboxes or navigation.
local Motion=require(game:GetService("ReplicatedStorage").Shared.CharacterMotion)
local A={};A.__index=A
function A.new()
 local self=setmetatable({models={},pending={},quality="High",nextScan=0,hits={},speed=1},A)
 local function bind(world)
  if world.Name~="Pathforge" then return end
  local function queue(o) if o:IsA("Model") then self.pending[o]=os.clock()+.25 end end
  for _,o in ipairs(world:GetDescendants()) do queue(o) end
  world.DescendantAdded:Connect(queue)
 end
 for _,o in ipairs(workspace:GetChildren()) do bind(o) end
 workspace.ChildAdded:Connect(bind)
 return self
end
function A:capture(model)
 local root=model:FindFirstChild("Root");local kind=model:GetAttribute("ArtKind")
 if not root or not kind then return end
 local parts={}
 for _,p in ipairs(model:GetDescendants()) do
  if p:IsA("BasePart") and p~=root and (Motion.kinds[kind] or p.Name=="Crystal facet" or p.Name=="Orbiting shard" or p.Name=="Voltage orb" or p.Name:find("hydraulic") or p.Name:find("gear") or p.Name=="Forge embers" or p.Name=="Ore deposit" or p.Name=="Portal glow") then
   local base=root.CFrame:ToObjectSpace(p.CFrame);local scale=model:GetScale()
   local group=Motion.kinds[kind] and Motion.group(p.Name,base.Position.X/scale,base.Position.Y/scale) or nil
   table.insert(parts,{part=p,base=base,name=p.Name,group=group})
  end
 end
 if #parts==0 then return end
 self.models[model]={root=root,kind=kind,parts=parts,lastPosition=root.Position,movingUntil=0,clock=0,pose={},scale=model:GetScale()}
end
function A:effects(effects)
 local towerCues={Brawler=true,Sniper=true,Critical=true,Pyromancer=true,Cryomancer=true,Tesla=true,Artillery=true,Repair=true,LevelUp=true}
 for _,e in ipairs(effects) do if towerCues[e.kind] then self.hits[e.x..":"..e.z]=os.clock() end end
end
function A:construction(on)
 if on==self.gridOn then return end;self.gridOn=on
 local world=workspace:FindFirstChild("Pathforge");if not world then return end
 local map=world:FindFirstChild("Map");if map then for _,p in ipairs(map:GetChildren()) do if p:IsA("BasePart") and p:GetAttribute("ConstructionGrid") then p.Transparency=on and .15 or 1;p.LocalTransparencyModifier=0 end end end
end
function A:update(dt,building)
 local now=os.clock()
 for key,at in pairs(self.hits) do if now-at>3 then self.hits[key]=nil end end
 for model,ready in pairs(self.pending) do if now>=ready then self.pending[model]=nil;if model.Parent then self:capture(model) end end end
 -- New replicated map parts can arrive after the first HUD update.
 if now>=self.nextScan then self.gridOn=nil;self.nextScan=now+1 end
 self:construction(building)
 local cap=self.quality=="Low" and 18 or self.quality=="Medium" and 40 or 90;local count=0
 local camera=workspace.CurrentCamera
 for model,v in pairs(self.models) do
  if not model.Parent then self.models[model]=nil;continue end
  if model:GetAttribute("ImportedArtActive") or count>=cap or (v.root.Position-camera.CFrame.Position).Magnitude>190 then continue end
  count+=1
  local root=v.root.CFrame
  if (root.Position-v.lastPosition).Magnitude>.01 then v.movingUntil=now+.2;v.lastPosition=root.Position end
  local key=tostring(model:GetAttribute("GridX"))..":"..tostring(model:GetAttribute("GridZ"))
  local strike=math.max(0,1-(now-(self.hits[key] or -100))/.22)
  if Motion.kinds[v.kind] then
   local attack=Motion.attacks[v.kind];local duration=Motion.clips[attack].duration
   local attacking=model:GetAttribute("Attacking")==true or now-(self.hits[key] or -100)<duration/math.max(1,self.speed)
   local mode=Motion.mode(v.kind,now<v.movingUntil,attacking)
   if mode~=v.mode then v.mode=mode;v.clock=0 end
   v.clock+=dt*math.clamp(self.speed,1,5)
   local pose=Motion.sample(mode,v.clock,true);local alpha=math.clamp(dt*14,0,1)
   local rotations={};for _,group in ipairs(Motion.channels) do local q=pose[group];rotations[group]=CFrame.new(0,0,0,q[1],q[2],q[3],q[4]) end
   local hip=Vector3.new(Motion.pivot("Body",v.scale));local body=CFrame.new(hip)*rotations.Body*CFrame.new(-hip)
   for _,group in ipairs(Motion.channels) do
    local pivot=Vector3.new(Motion.pivot(group,v.scale))
    local anchor=(group=="Head" or group=="ArmNeg" or group=="ArmPos") and body:PointToWorldSpace(pivot) or pivot
    local delta=CFrame.new(0,pose.bob*v.scale,0)*CFrame.new(anchor)*rotations[group]*CFrame.new(-pivot)
    v.pose[group]=v.pose[group] and v.pose[group]:Lerp(delta,alpha) or delta
   end
   for _,p in ipairs(v.parts) do if p.part.Parent then
    p.part.CFrame=root*v.pose[p.group]*p.base
   end end
   continue
  end
  for _,p in ipairs(v.parts) do if p.part.Parent then
   local cf=p.base;local side=cf.Position.X>=0 and 1 or -1
   if v.kind=="Summoner" or v.kind=="Core" or v.kind=="ChargingStation" or v.kind=="Cryomancer" or v.kind=="Tesla" then
    local center=v.kind=="Core" and 3.3 or v.kind=="ChargingStation" and 2.75 or 3.1
    cf=CFrame.new(0,center,0)*CFrame.Angles(0,now*.6,0)*CFrame.new(0,math.sin(now*2)*.10,0)*CFrame.new(0,-center,0)*cf
   elseif v.kind=="Engineer" then cf*=CFrame.Angles(0,0,math.sin(now*1.6)*.06)
   elseif v.kind=="Banker" then cf=CFrame.new(1.36,2.18,0)*CFrame.Angles(now*.6,0,0)*CFrame.new(-1.36,-2.18,0)*cf
   elseif p.name=="Armored fist" then cf*=CFrame.new(0,math.sin(now*2)*.025,-strike*.35)
   elseif p.name=="Long rifle barrel" or p.name=="Muzzle ring" then cf=CFrame.new(0,0,strike*.12)*cf
   elseif p.name=="Forge embers" or p.name=="Portal glow" then p.part.LocalTransparencyModifier=.05+.05*math.sin(now*3)
   elseif p.name=="Ore deposit" then cf*=CFrame.new(0,math.sin(now*2+cf.Position.X)*.04,0) end
   p.part.CFrame=root*cf
  end end
 end
end
return A
