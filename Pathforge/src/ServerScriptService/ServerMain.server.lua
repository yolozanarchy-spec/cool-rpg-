-- Lobby/session adapter. One active battlefield, one solo defender or a red/blue duel.
local Players=game:GetService("Players");local RunService=game:GetService("RunService");local RS=game:GetService("ReplicatedStorage")
local Config=require(RS:WaitForChild("Shared"):WaitForChild("Config"))
local Hub=require(RS.Shared.HubRules)
local DataStore=nil
pcall(function() DataStore=game:GetService("DataStoreService"):GetDataStore("PathforgeCollection_v1") end)
Players.CharacterAutoLoads=true
local remotes=RS:FindFirstChild("Remotes") or Instance.new("Folder");remotes.Name="Remotes";remotes.Parent=RS
local function remote(name) local r=remotes:FindFirstChild(name) or Instance.new("RemoteEvent");r.Name=name;r.Parent=remotes;return r end
local Action=remote("Action");local State=remote("State");local Feedback=remote("Feedback");local Effects=remote("Effects")
local Services=script.Parent.Services
local Collection=require(Services.CollectionService);local Repository=require(Services.ProfileRepository)
local Lobby=require(Services.LobbyService);local LobbyWorld=require(Services.LobbyWorld);local World=require(Services.WorldService)
local collections=Collection.new();local sessions=Lobby.new(collections);local lobbyWorld=LobbyWorld.new()
local job=game.JobId~="" and game.JobId or game:GetService("HttpService"):GenerateGUID(false)
local repository=Repository.new({update=function(key,transform)
 if not DataStore then error("Cloud collection store unavailable") end
 return DataStore:UpdateAsync(key,transform)
end},job,os.time)
local world=nil;local buckets={};local accumulator=0;local snapshotClock=0;local saveClock=0
local function saveProfile(owner,profile,release)
 if release then
  local deadline=os.clock()+10
  while repository.sessions[owner] and repository.sessions[owner].saving and os.clock()<deadline do task.wait(.1) end
 end
 return repository:save(owner,profile,release)
end
local function rootOf(player) local char=player.Character;return char and char:FindFirstChild("HumanoidRootPart") end
local function position(player,g)
 local root=rootOf(player);local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 if not root or not h or h.Health<=0 then return nil,root end
 local c=g.config;return {x=root.Position.X/c.CellSize+(c.GridSize+1)/2,z=root.Position.Z/c.CellSize+(c.GridSize+1)/2},root
end
local function feedback(player,ok,message) if player.Parent then Feedback:FireClient(player,ok,message or "Done") end end
local function placeCharacter(player,destination)
 local b=buckets[player];local char=player.Character;local root=rootOf(player)
 if not b or not char or not root then return end
 b.mode="Character";b.sprint=false;root.Anchored=false;root.AssemblyLinearVelocity=Vector3.zero;char:PivotTo(destination)
 local h=char:FindFirstChildOfClass("Humanoid");if h then h.AutoRotate=true;h.WalkSpeed=16 end
 if sessions:inMatch(player.UserId) then sessions.active.game:setCameraMode(player.UserId,"Character") end
end
local function syncWorld()
 local m=sessions.active
 if m and (not world or world.g~=m.game) then if world then world.root:Destroy() end;world=World.new(m.game);world:sync() end
 if not m and world then world.root:Destroy();world=nil end
 for player,b in pairs(buckets) do
  local id=sessions:inMatch(player.UserId) and m.id or 0
  if b.matchID~=id then b.matchID=id;b.menu=nil;b.pad=nil;placeCharacter(player,id~=0 and world:safeCFrame() or lobbyWorld:spawn());snapshotClock=Config.SnapshotInterval end
 end
end
local function characterSetup(player,char)
 local h=char:WaitForChild("Humanoid",10);local root=char:WaitForChild("HumanoidRootPart",10)
 if not h or not root or not buckets[player] then return end
 local function group(p) if p:IsA("BasePart") then p.CollisionGroup="PFAvatar" end end
 for _,p in ipairs(char:GetDescendants()) do group(p) end;char.DescendantAdded:Connect(group)
 local force=Instance.new("ForceField");force.Name="PrototypeInvulnerability";force.Visible=false;force.Parent=char
 h.MaxHealth=1000000;h.Health=h.MaxHealth
 placeCharacter(player,sessions:inMatch(player.UserId) and world and world:safeCFrame() or lobbyWorld:spawn())
end
local function load(player)
 local b=buckets[player];if not b or b.loading then return end;b.loading=true
 local profile,status=repository:load(player.UserId);b.loading=false
 if buckets[player]~=b then if profile then saveProfile(player.UserId,profile,true) end;return end
 if profile then collections.profiles[player.UserId]=profile;b.saveMessage=nil;b.pad=nil
 else b.saveMessage="Inventory is active in another server. Waiting for its save lock…";task.delay(10,function() if buckets[player]==b then load(player) end end) end
 snapshotClock=Config.SnapshotInterval
end
local function join(player)
 buckets[player]={tokens=40,time=os.clock(),mode="Character",sprint=false,matchID=0,menu=nil}
 player.CharacterAdded:Connect(function(char) characterSetup(player,char) end)
 if player.Character then task.spawn(characterSetup,player,player.Character) end
 task.spawn(load,player)
end
Players.PlayerAdded:Connect(join);for _,p in ipairs(Players:GetPlayers()) do join(p) end
Players.PlayerRemoving:Connect(function(player)
 local b=buckets[player];buckets[player]=nil;sessions:remove(player.UserId);syncWorld()
 local profile=collections.profiles[player.UserId]
 if profile then saveProfile(player.UserId,profile,true);if collections.profiles[player.UserId]==profile then collections.profiles[player.UserId]=nil end end
 if b then b.removed=true end
end)
local collectionActions={equip=true,mutate=true,rerollMutation=true,swapMutation=true,clearMutation=true,favorite=true,lockUnit=true,crate=true,recruit=true,chart=true}
Action.OnServerEvent:Connect(function(player,action,payload)
 local b=buckets[player];if not b then return end
 local now=os.clock();b.tokens=math.min(40,b.tokens+(now-b.time)*25);b.time=now
 if b.tokens<1 then return end;b.tokens-=1
 if type(action)~="string" or #action>24 or type(payload)~="table" then return end
 local p={};for _,name in ipairs({"x","z","toX","toZ","kind","side","stat","mode","rotation","wallOnly","active","sessionID","input","value","id","slot","unitID","otherID","mutation","budget","buildTime","duration","menu","random"}) do
  local v=payload[name]
  if type(v)=="string" and #v<=64 then p[name]=v elseif type(v)=="number" and v==v and math.abs(v)<1e9 then p[name]=v elseif type(v)=="boolean" then p[name]=v end
 end
 local ok,message=false,nil;local owner=player.UserId
 if action=="requestState" then snapshotClock=Config.SnapshotInterval;return
 elseif action=="lobbyReturn" or action=="restart" then ok,message=sessions:returnToLobby(owner)
 elseif action=="queue" then local root=rootOf(player);if root and lobbyWorld:padAt(root.Position)==p.side and not sessions:inMatch(owner) then ok,message=sessions:queue(owner,p.side) else message="Step onto the matching lobby platform" end
 elseif action=="settings" then ok,message=sessions:configure(owner,p)
 elseif action=="ready" then ok,message=sessions:ready(owner)
 elseif action=="leaveQueue" then ok,message=sessions:leaveQueue(owner)
 elseif action=="hubTravel" then
  local destination=Hub.destination(p.menu,sessions:inMatch(owner),sessions:busy(owner))
  if not collections.profiles[owner] then message="Collection is still loading"
  elseif not destination or not rootOf(player) then message="Hub travel is available while free in the lobby"
  else
   placeCharacter(player,CFrame.lookAt(Vector3.new(destination.x,3,destination.z),Vector3.new(0,3,281)))
   b.menu=p.menu~="Lobby" and p.menu or nil;b.pad=nil;ok=true
  end
 elseif action=="inventoryOpen" or action=="stationOpen" then
  local menu=action=="inventoryOpen" and "Inventory" or p.menu;local root=rootOf(player)
  if not collections.profiles[owner] then message="Inventory is still loading"
  elseif Hub.canOpen(menu,root and root.Position,sessions:inMatch(owner)) then
   b.menu=menu;ok=true
   if sessions:inMatch(owner) then
    local g=sessions.active.game;g.minigames:cancel(owner,"Activity closed to view inventory. No reward.");g.repairHolds[owner]=nil
   end
  else message="Approach the matching lobby station" end
 elseif action=="inventoryClose" or action=="menuClose" then b.menu=nil;ok=true
 elseif collectionActions[action] then
  local root=rootOf(player)
  if Hub.permitAction(b.menu,action,root and root.Position,sessions:inMatch(owner)) then ok,message=collections:action(owner,action,p,sessions:busy(owner))
  else message="Use the matching lobby station for this action" end
 elseif action=="sprint" then b.sprint=p.active==true;if sessions:inMatch(owner) then sessions.active.game.sprinting[owner]=b.sprint end;ok=true
 elseif action=="camera" then
  if p.mode=="Character" or (p.mode=="Commander" and sessions:inMatch(owner)) then
   b.mode=p.mode;b.sprint=false;local root=rootOf(player);local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
   if root then root.Anchored=p.mode=="Commander" end
   if h then h:Move(Vector3.zero);h.AutoRotate=p.mode=="Character" end
   if sessions:inMatch(owner) then sessions.active.game:setCameraMode(owner,p.mode) end;ok=true
  else message="Commander view is available inside a match" end
 elseif sessions:inMatch(owner) then
  local g=sessions.active.game;local pos=position(player,g);g:setPlayerPosition(owner,pos)
  if b.menu and (action=="miniStart" or action=="minigameStart") then message="Close inventory before using a station"
  else ok,message=g:action(owner,action,p) end
 else message="Choose a lobby platform to begin" end
 syncWorld();feedback(player,ok,message);snapshotClock=Config.SnapshotInterval
end)
RunService.Heartbeat:Connect(function(dt)
 accumulator=math.min(accumulator+dt,.5);local steps=0
 while accumulator>=Config.Tick and steps<5 do
  for player,b in pairs(buckets) do
   local root=rootOf(player);local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
   if sessions:inMatch(player.UserId) then
    local g=sessions.active.game;local pos=position(player,g);g:setPlayerPosition(player.UserId,pos)
    if h then h.WalkSpeed=(b.sprint and 24 or 16)*g:movementMultiplier(player.UserId) end
    if root and world then
     local gx,gz=math.floor(root.Position.X/g.config.CellSize+(g.grid.n+1)/2+.5),math.floor(root.Position.Z/g.config.CellSize+(g.grid.n+1)/2+.5)
     if root.Position.Y< -25 or (root.Position.Y< 0 and g.grid.terrain[g.grid:key(gx,gz)]=="Water") then placeCharacter(player,world:safeCFrame()) end
    end
   else
    if h then h.WalkSpeed=b.sprint and 24 or 16 end
    if root then
     if root.Position.Y< -25 or not Hub.contains(root.Position) then placeCharacter(player,lobbyWorld:spawn()) end
     local pad=lobbyWorld:padAt(root.Position)
     if pad~=b.pad then
      b.pad=pad
      if pad then local ok,message=sessions:queue(player.UserId,pad);feedback(player,ok,message);snapshotClock=Config.SnapshotInterval end
     end
    end
   end
  end
  sessions:update(Config.Tick);syncWorld();accumulator-=Config.Tick;steps+=1
 end
 if world and steps>0 then world:sync() end
 snapshotClock+=dt;saveClock+=dt
 if snapshotClock>=Config.SnapshotInterval then
  for player,b in pairs(buckets) do
   local app=sessions:snapshot(player.UserId);app.menu=b.menu;app.inventoryOpen=b.menu=="Inventory";app.saveStatus=b.saveMessage or repository:status(player.UserId)
   local state=sessions:inMatch(player.UserId) and sessions.active.game:snapshot() or {}
   state.session=app;if state.player then state.player.cameraMode=b.mode end
   State:FireClient(player,state)
  end;snapshotClock=0
 end
 if sessions.active and #sessions.active.game.effects>0 then
  local g=sessions.active.game
  for player in pairs(buckets) do if sessions:inMatch(player.UserId) then Effects:FireClient(player,g.effects) end end;g.effects={}
 end
 if saveClock>=45 then
  saveClock=0
  for owner,profile in pairs(collections.profiles) do task.spawn(function() saveProfile(owner,profile,false);snapshotClock=Config.SnapshotInterval end) end
 end
end)
game:BindToClose(function()
 local pending=0
 for owner,profile in pairs(collections.profiles) do pending+=1;task.spawn(function() saveProfile(owner,profile,true);pending-=1 end) end
 local deadline=os.clock()+25;while pending>0 and os.clock()<deadline do task.wait(.1) end
end)
