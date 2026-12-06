-- One authoritative defender and spectators; avatars do not affect navigation occupancy.
local Players=game:GetService("Players");local RunService=game:GetService("RunService");local RS=game:GetService("ReplicatedStorage")
Players.CharacterAutoLoads=true
local remotes=RS:FindFirstChild("Remotes") or Instance.new("Folder");remotes.Name="Remotes";remotes.Parent=RS
local function remote(name) local r=remotes:FindFirstChild(name) or Instance.new("RemoteEvent");r.Name=name;r.Parent=remotes;return r end
local Action=remote("Action");local State=remote("State");local Feedback=remote("Feedback");local Effects=remote("Effects")
local Game=require(script.Parent.Services.GameService);local World=require(script.Parent.Services.WorldService)
local match=nil;local world=nil;local buckets={};local accumulator=0;local snapshotClock=0
local function characterSetup(player,character)
 local humanoid=character:WaitForChild("Humanoid",10);local root=character:WaitForChild("HumanoidRootPart",10)
 if not humanoid or not root or not match or not world then return end
 local function configure(p) if p:IsA("BasePart") then p.CollisionGroup="PFAvatar" end end
 for _,p in ipairs(character:GetDescendants()) do configure(p) end
 character.DescendantAdded:Connect(configure)
 local force=Instance.new("ForceField");force.Name="PrototypeInvulnerability";force.Visible=false;force.Parent=character
 humanoid.MaxHealth=1000000;humanoid.Health=humanoid.MaxHealth;humanoid.WalkSpeed=match.config.Player.WalkSpeed
 local b=buckets[player];if b then b.mode="Character";b.sprint=false end
 match:setCameraMode(player.UserId,"Character")
 character:PivotTo(world:safeCFrame());root.Anchored=false
 -- Death/respawn is independent of the running match; Roblox auto-respawns as usual.
end
local function join(player)
 if not match then match=Game.new(player.UserId);world=World.new(match);world:sync() end
 buckets[player]={tokens=40,time=os.clock(),mode="Character",sprint=false}
 match:setCameraMode(player.UserId,"Character")
 player.CharacterAdded:Connect(function(character) characterSetup(player,character) end)
 if player.Character then task.spawn(characterSetup,player,player.Character) end
end
Players.PlayerAdded:Connect(join);for _,p in ipairs(Players:GetPlayers()) do join(p) end
Players.PlayerRemoving:Connect(function(player)
 buckets[player]=nil
 if match then match:removePlayer(player.UserId) end
 if match and match.ownerID==player.UserId then
  local successor=nil;for _,p in ipairs(Players:GetPlayers()) do if p~=player then successor=p;break end end
  if successor then
   match.ownerID=successor.UserId
   for _,objects in ipairs({match.grid.towers,match.grid.walls}) do for _,obj in pairs(objects) do obj.owner=successor.UserId end end
  else match=nil;if world then world.root:Destroy();world=nil end;accumulator=0 end
 end
end)
local function position(player)
 local character=player.Character;local root=character and character:FindFirstChild("HumanoidRootPart")
 local humanoid=character and character:FindFirstChildOfClass("Humanoid")
 if not root or not humanoid or humanoid.Health<=0 or not match then return nil end
 local cell=match.config.CellSize;local middle=(match.config.GridSize+1)/2
 return {x=root.Position.X/cell+middle,z=root.Position.Z/cell+middle},root
end
Action.OnServerEvent:Connect(function(player,action,payload)
 if not match then return end
 local b=buckets[player];if not b then return end
 local now=os.clock();b.tokens=math.min(40,b.tokens+(now-b.time)*25);b.time=now
 if b.tokens<1 then return end;b.tokens-=1
 if type(payload)~="table" or type(action)~="string" or #action>24 then return end
 local p={};for _,name in ipairs({"x","z","toX","toZ","kind","side","stat","mode","rotation","wallOnly","active","sessionID","input","value","id"}) do
  local v=payload[name]
  if type(v)=="string" then if #v<=64 then p[name]=v end
  elseif type(v)=="number" then if v==v and math.abs(v)<1e9 then p[name]=v end
  elseif type(v)=="boolean" then p[name]=v end
 end
 local pos,root=position(player);match:setPlayerPosition(player.UserId,pos)
 local ok,message=false,nil
 if action=="camera" then
  if p.mode=="Character" or p.mode=="Commander" then
   b.mode=p.mode;b.sprint=false;match.sprinting[player.UserId]=false;match:setCameraMode(player.UserId,p.mode)
   if root then root.Anchored=p.mode=="Commander";local h=player.Character:FindFirstChildOfClass("Humanoid");if h then h:Move(Vector3.zero);h.AutoRotate=p.mode=="Character" end end
   ok=true
  else message="Unknown camera mode" end
 elseif action=="sprint" then b.sprint=p.active==true;match.sprinting[player.UserId]=b.sprint;ok=true
 else
  -- Client mode claims do not bypass character construction range. Use server-owned mode.
  if b.mode=="Character" and (action=="place" or action=="relocate" or action=="spawn" or action=="goal") then
   local x,z=p.x,p.z;if action=="relocate" then x,z=p.toX,p.toZ end
   if not pos or type(x)~="number" or type(z)~="number" or ((x-pos.x)^2+(z-pos.z)^2)*match.config.CellSize^2>match.config.Player.BuildRange^2 then message="Move closer, or switch to Commander mode" end
  end
  if not message then ok,message=match:action(player.UserId,action,p) end
  if ok and action=="restart" then
   for _,other in ipairs(Players:GetPlayers()) do
    local state=buckets[other];if state then match:setCameraMode(other.UserId,state.mode) end
    local char=other.Character;if char and world then char:PivotTo(world:safeCFrame()) end
   end
  end
 end
 Feedback:FireClient(player,ok,message or "Done");snapshotClock=match.config.SnapshotInterval
end)
RunService.Heartbeat:Connect(function(dt)
 if not match then return end
 accumulator=math.min(accumulator+dt,.5);local steps=0
 while accumulator>=match.config.Tick and steps<5 do
  for player,b in pairs(buckets) do
   local pos,root=position(player)
   match:setPlayerPosition(player.UserId,pos)
   if pos then
    local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed=(b.sprint and match.config.Player.SprintSpeed or match.config.Player.WalkSpeed)*match:movementMultiplier(player.UserId) end
    if root.Position.Y< -25 and world then root.AssemblyLinearVelocity=Vector3.zero;player.Character:PivotTo(world:safeCFrame()) end
   end
  end
  match:update(match.config.Tick);accumulator-=match.config.Tick;steps+=1
 end
 if steps>0 or snapshotClock>=match.config.SnapshotInterval then world:sync() end;snapshotClock+=dt
 if snapshotClock>=match.config.SnapshotInterval then State:FireAllClients(match:snapshot());snapshotClock=0 end
 if #match.effects>0 then Effects:FireAllClients(match.effects);match.effects={} end
end)
