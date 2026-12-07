local function shared(name) return require(if script then script.Parent.Parent.Parent.ReplicatedStorage.Shared[name] else "../../ReplicatedStorage/Shared/"..name) end
local function service(name) return require(if script then script.Parent[name] else "./"..name) end
local Config=shared("Config");local Grid=service("GridService");local Nav=service("NavigationService")
local Game={};Game.__index=Game
function Game.new(ownerID,overrides)
 local self=setmetatable({},Game);self.config=table.clone(Config)
 for k,v in pairs(overrides or {}) do self.config[k]=v end
 self.ownerID=ownerID;self.serial=0;self.random=math.random
 self.towerDefs=shared("TowerDefinitions");self.enemyDefs=shared("EnemyDefinitions");self.statDefs=shared("StatDefinitions");self.waves=shared("WaveDefinitions")
 self.mutations=service("MutationService");self.milestones=service("MilestoneService");self.upgrade=service("UpgradeService");self.economy=service("EconomyService");self.combat=service("CombatService");self:reset();return self
end
function Game:nextID() self.serial+=1;return self.serial end
function Game:effect(x,z,tx,tz,kind) if #self.effects<100 then table.insert(self.effects,{x=x,z=z,tx=tx,tz=tz,kind=kind}) end end
function Game:reset()
 self.entryPreviewVersion=nil;self.entryPreviewChoices=nil;self.terrainCells=nil
 self.grid=Grid.new(self.config)
 if self.config.EntryChoice then self.grid.spawn=table.clone(self.config.EntryChoice) end
 if self.config.GenerateTerrain then service("TerrainService").generate(self.grid,self.config.MapSeed or math.random(1,2147483646),self.config.TerrainLayout) end
 self.buildModes={[self.ownerID]=false};self.portals=service("PortalService").new(self)
 self.nav=Nav.new(self.grid,self.config)
 self.money=self.config.StartMoney;self.health=self.config.BaseHealth;self.phase="Preparation";self.wave=0;self.locked=false
 self.freeWallsRemaining=self.config.FreeWalls;self.positions={};self.cameraModes={[self.ownerID]="Commander"};self.sprinting={};self.repairHolds={};self.rallyReadyAt=0
 self.buffs=service("BuffService").new(self);self.minigames=service("MiniGameService").new(self)
 self.realTime=0;self.speed=1;self.autoSkip=false
 self.loadout=self.config.Loadout;self.completedWaves=0
 self.wallCount=0;self.towerCount=0;self.kills=0;self.leaks=0;self.time=0;self.effects={};self.lastTickMS=0
 self.message="Choose your route. Build your defense. Start when ready."
 self.spatial=service("SpatialService").new();self.building=service("BuildingService").new(self)
 self.enemies=service("EnemyService").new(self);self.summons=service("SummonService").new(self)
 self.towers=service("TowerService").new(self);self.waveService=service("WaveService").new(self)
 self.statuses=service("StatusService").new(self);self.supplies=service("SupplyService").new(self)
end
function Game:setPlayerPosition(owner,position)
 if type(position)=="table" and type(position.x)=="number" and type(position.z)=="number" and position.x==position.x and position.z==position.z and math.abs(position.x)<1000 and math.abs(position.z)<1000 then self.positions[owner]={x=position.x,z=position.z} else self.positions[owner]=nil end
end
function Game:setCameraMode(owner,mode)
 if owner~=self.ownerID or not table.find({"Character","Commander"},mode) then return false,"Invalid camera mode" end
 self.cameraModes[owner]=mode;return true
end
function Game:within(owner,x,z,studs)
 local pos=self.positions[owner];return pos~=nil and type(x)=="number" and type(z)=="number" and (pos.x-x)^2+(pos.z-z)^2<=(studs/self.config.CellSize)^2
end
function Game:removePlayer(owner)
 self.minigames:cancel(owner,"Player left. No reward.");self.minigames.cooldowns[owner]=nil;self.minigames.results[owner]=nil
 self.positions[owner]=nil;self.cameraModes[owner]=nil;self.sprinting[owner]=nil;self.repairHolds[owner]=nil
 if owner==self.ownerID then self.buffs:clear();self.rallyReadyAt=0 end
end
function Game:movementMultiplier(owner) return self.buffs:factor("MovementSpeed",owner) end
function Game:effectiveStats(t)
 local s=self.buffs:apply(t)
 if s.SummonLimit then s.SummonLimit=math.min(self.config.MaxSummonsPerTower,s.SummonLimit) end
 return s
end
function Game:damageCore(amount)
 local remainder=self.buffs:absorb(amount);self.health=math.max(0,self.health-remainder);return remainder
end
function Game:rally(owner)
 if self.phase~="Combat" then return false,"Rally is available during waves" end
 if self.time<self.rallyReadyAt then return false,"Rally is cooling down" end
 local pos=self.positions[owner];if not pos then return false,"Character location unavailable" end
 local targets={};local n=0
 for _,t in pairs(self.grid.towers) do if t.owner==owner and self:within(owner,t.x,t.z,self.config.Rally.Radius) then targets[t.id]=true;n+=1 end end
 if n==0 then return false,"Approach your towers to rally them" end
 self.buffs:add({id="Rally",source="Rally",target=targets,stat="AttackSpeed",magnitude=self.config.Rally.Bonus,duration=self.config.Rally.Duration})
 self.rallyReadyAt=self.time+self.config.Rally.Cooldown
 self:effect(pos.x,pos.z,pos.x,pos.z,"Rally");return true,"Nearby towers are rallied"
end
function Game:repairHold(owner,p)
 if p.active==false then self.repairHolds[owner]=nil;return true end
 if self.phase~="Combat" and self.phase~="Preparation" then return false,"No active match" end
 if not self.grid:available(p.x,p.z) then return false,"Invalid tower" end
 local t=self.grid.towers[self.grid:key(p.x,p.z)]
 if not t or t.owner~=owner or not self:within(owner,t.x,t.z,self.config.Player.InteractionRange) then return false,"Approach the tower to repair" end
 if t.hp>=t.stats.Health then return false,"Tower is already healthy" end
 if self.money<=0 then return false,"Not enough repair money" end
 self.repairHolds[owner]={towerID=t.id,key=self.grid:key(t.x,t.z),lastAt=self.realTime};return true
end
function Game:updateRepairs(dt)
 for owner,hold in pairs(self.repairHolds) do
  local t=self.grid.towers[hold.key]
  if not t or t.id~=hold.towerID or t.owner~=owner or self.realTime-hold.lastAt>self.config.ManualRepair.HeartbeatTimeout or not self:within(owner,t.x,t.z,self.config.Player.InteractionRange) or t.hp>=t.stats.Health then self.repairHolds[owner]=nil;continue end
  local amount=math.min(t.stats.Health-t.hp,self.config.ManualRepair.Rate*dt,self.money/self.config.ManualRepair.CostPerHP)
  if amount<=0 then self.repairHolds[owner]=nil;continue end
  self.money-=amount*self.config.ManualRepair.CostPerHP
  local bucket=math.ceil(t.hp/math.max(1,t.stats.Health/4));t.hp+=amount
  if bucket~=math.ceil(t.hp/math.max(1,t.stats.Health/4)) then self.grid:touch() end
  self:effect(t.x,t.z,t.x,t.z,"Repair")
 end
end
function Game:clearMatchEffects()
 self.buildModes[self.ownerID]=false
 self.buffs:clear();self.repairHolds={};self.minigames:cancel(self.ownerID)
end
function Game:layout(action,p)
 local grid=self.grid
 if not self.buildModes[self.ownerID] then return false,"Enter Build Mode first" end
 if self.locked or self.phase~="Preparation" then return false,"Layout locked after wave one starts" end
 if action=="entryChoice" then
  local choices=shared("EntryPool").candidates(grid,self.config.MinSeparation)
  local chosen=nil
  if p.random==true then chosen=#choices>0 and choices[self.random(1,#choices)] or nil
  else for _,choice in ipairs(choices) do if choice.x==p.x and choice.z==p.z then chosen=choice;break end end end
  if not chosen then return false,"Choose one of the previewed, connected entry points" end
  grid.spawn=table.clone(chosen);grid:touch();return true,"Entry selected. Preview the route before starting."
 elseif action=="boundary" then
  if not table.find({"North","South","East","West"},p.side) then return false,"Unknown boundary" end
  local previous=grid.boundary;grid.boundary=p.side
  local valid=grid:reachable()
  for _,objects in ipairs({grid.walls,grid.towers}) do for _,obj in pairs(objects) do if grid:blocked(obj.x,obj.z) then valid=false end end end
  if not valid then grid.boundary=previous;return false,"Boundary would block an entry, goal, or structure" end
 else
  if not grid:available(p.x,p.z) then return false,"Invalid marker cell" end
  local k=grid:key(p.x,p.z)
  if grid.walls[k] or grid.towers[k] or grid.supplies[k] then return false,"Marker overlaps a structure" end
  if action=="spawn" and not grid:entry(p.x,p.z) then return false,"Choose a marked entry along an open edge" end
  local other=if action=="spawn" then grid.goal else grid.spawn
  if math.abs(other.x-p.x)+math.abs(other.z-p.z)<self.config.MinSeparation then return false,"Spawn and core must be farther apart" end
  if action=="goal" then for _,site in ipairs(grid.portalSites) do if math.abs(site.x-p.x)+math.abs(site.z-p.z)<self.config.MinSeparation then return false,"Keep the Core away from future portal sites" end end end
  local old=grid[action];grid[action]={x=p.x,z=p.z}
  if not grid:reachable() then grid[action]=old;return false,"No permanent route remains" end
 end
 grid:touch();return true
end
function Game:canBuild() return self.phase=="Preparation" or (self.phase=="Combat" and self.config.BuildDuringWaves==true) end
function Game:action(owner,action,p)
 if action=="sendEnemy" and self.siege and type(p)=="table" then return self.siege:send(owner,p.kind) end
 if owner~=self.ownerID then return false,"Spectator: only the defender can build" end
 if type(action)~="string" or type(p)~="table" then return false,"Invalid request" end
 if action=="restart" then if self.phase~="Victory" and self.phase~="Defeat" then return false,"Finish the match before restarting" end;self:reset();return true end
 if self.phase=="Victory" or self.phase=="Defeat" then return false,"Restart to build again" end
 if action=="buildMode" then
  if type(p.active)~="boolean" then return false,"Invalid Build Mode setting" end
  self.buildModes[owner]=p.active;return true,p.active and "Build Mode enabled" or "Combat Mode enabled"
 elseif action=="portalInterval" then
  if self.locked or not table.find({5,10},p.value) then return false,"Choose five or ten waves before starting" end
  self.portals.interval=p.value;self.portals.nextThreshold=p.value;return true
 elseif action=="speed" then
  if self.siege then return false,"Siege speed is fixed at 1x for both sides" end
  if type(p.value)~="number" or p.value~=p.value or p.value%1~=0 or p.value<1 or p.value>self.config.MaxSpeed then return false,"Choose speed 1 to 5" end
  self.speed=p.value;return true,"Simulation speed updated"
 elseif action=="autoSkip" then
  if self.siege then return false,"Auto Skip is available in solo runs" end
  if type(p.active)~="boolean" then return false,"Invalid Auto Skip setting" end
  self.autoSkip=p.active;self.waveService.nextWaveAt=nil
  return true,p.active and "Auto Skip on: later waves overlap surviving enemies" or "Auto Skip off: waves continue as they clear"
 elseif action=="milestone" then
  if not self.grid:available(p.x,p.z) then return false,"Invalid tower" end
  local t=self.grid.towers[self.grid:key(p.x,p.z)]
  if not t or t.owner~=owner then return false,"Not your tower" end
  return self.milestones.choose(self,t,p.id)
 elseif action=="camera" then return self:setCameraMode(owner,p.mode)
 elseif action=="sprint" then self.sprinting[owner]=p.active==true;return true
 elseif action=="rally" then return self:rally(owner)
 elseif action=="repairHold" then return self:repairHold(owner,p)
 elseif action=="miniStart" or action=="minigameStart" then return self.minigames:start(owner,p.kind,self.config.PracticeMiniGames==true and self.phase=="Preparation")
 elseif action=="miniInput" or action=="minigameInput" then return self.minigames:input(owner,p.sessionID,p.input)
 elseif action=="miniCancel" or action=="minigameCancel" then
  local active=self.minigames.sessions[owner]
  if p.sessionID~=nil and (not active or p.sessionID~=active.id) then return false,"Expired mini-game session" end
  return self.minigames:cancel(owner,"Mini-game cancelled. No reward.")
 elseif action=="relocate" then
  if self.cameraModes[owner]=="Character" and not self:within(owner,p.toX,p.toZ,self.config.Player.BuildRange) then return false,"Destination beyond character build range" end
  return self.building:relocate(owner,p.x,p.z,p.toX,p.toZ)
 elseif action=="place" then
  if self.cameraModes[owner]=="Character" and not self:within(owner,p.x,p.z,self.config.Player.BuildRange) then return false,"Move closer or use commander mode" end
  local rotation=if type(p.rotation)=="number" and p.rotation==p.rotation and math.abs(p.rotation)<10000 then math.floor(p.rotation/90)*90 else 0
  local kind=p.kind;local unit=nil
  if not shared("BuildingDefinitions").Types[kind] and self.loadout then
   if type(p.slot)~="number" or p.slot%1~=0 or p.slot<1 or p.slot>6 then return false,"Choose an equipped loadout slot" end
   unit=self.loadout[p.slot];if not unit or not self.towerDefs[unit.kind] then return false,"That loadout slot is empty" end
   kind=unit.kind
  end
  return self.building:place(owner,kind,p.x,p.z,rotation,unit)
 elseif action=="removeSupply" then return self.supplies:remove(owner,p.x,p.z)
 elseif action=="sell" then return self.building:sell(owner,p.x,p.z,p.wallOnly==true)
 elseif action=="repair" then return self.building:repair(owner,p.x,p.z)
 elseif action=="start" then if self.siege then return self.siege:start() end;return self.waveService:start()
 elseif action=="spawn" or action=="goal" or action=="boundary" or action=="entryChoice" then return self:layout(action,p)
 elseif action=="upgrade" or action=="target" then
  if not self:canBuild() or not self.grid:available(p.x,p.z) then return false,"No active match" end
  local t=self.grid.towers[self.grid:key(p.x,p.z)]
  if not t or t.owner~=owner then return false,"Not your tower" end
  if action=="target" then
   if not table.find({"First","Nearest","Strongest"},p.mode) then return false,"Unknown target mode" end;t.targeting=p.mode;return true
  end
  if p.stat=="SummonLimit" and self:effectiveStats(t).SummonLimit and self:effectiveStats(t).SummonLimit>=self.config.MaxSummonsPerTower then return false,"Summon limit reached" end
  local ok,msg=self.upgrade.spend(t,p.stat,self.towerDefs,self.statDefs);if ok then self.grid:touch() end;return ok,msg
 end
 return false,"Unknown action"
end
function Game:simulationStep(dt)
 self.time+=dt;self.buffs:update()
 if self.phase~="Combat" then
  if self.phase=="Preparation" then self:updateRepairs(dt) end
  return
 end
 self:updateRepairs(dt);self.spatial:rebuild(self.enemies.units)
 self.towers:update(dt);self.statuses:update(dt);self.supplies:update(dt);self.summons:update(dt);self.enemies:update(dt)
 if self.health<=0 then self.phase="Defeat";self.message="The core has fallen. Try a new maze." else self.waveService:update(dt) end
 if self.phase~="Combat" then
  self.minigames:cancel(self.ownerID);self.repairHolds={}
  if self.phase=="Victory" or self.phase=="Defeat" then self:clearMatchEffects();self.autoSkip=false;self.waveService.nextWaveAt=nil end
 end
end
function Game:update(dt)
 if type(dt)~="number" or dt~=dt or dt<=0 or dt==math.huge then return end
 local started=os.clock();self.realTime+=dt;self.minigames:update(dt);self.portals:update()
 if self.siege then self.siege:prepare() end
 if self.phase=="Combat" then
  local remaining=dt*self.speed
  while remaining>.000001 and self.phase=="Combat" do local step=math.min(self.config.Tick,remaining);self:simulationStep(step);remaining-=step end
 else self:simulationStep(dt) end
 self.lastTickMS=(os.clock()-started)*1000
end
function Game:entryPreview()
 if self.locked then return {} end
 if self.entryPreviewVersion~=self.grid.version then
  self.entryPreviewVersion=self.grid.version;self.entryPreviewChoices=shared("EntryPool").candidates(self.grid,self.config.MinSeparation)
 end
 return self.entryPreviewChoices
end
function Game:terrainData()
 if not self.terrainCells then
  self.terrainCells={};for key,kind in pairs(self.grid.terrain) do table.insert(self.terrainCells,{x=(key-1)%self.grid.n+1,z=math.floor((key-1)/self.grid.n)+1,kind=kind}) end
 end;return self.terrainCells
end
function Game:snapshot()
 local activeWaves,nextWaveIn=self.waveService:snapshot()
 local cards=nil
 if self.loadout then cards={};for i=1,6 do local u=self.loadout[i]
  if u and self.towerDefs[u.kind] then local stats=self.upgrade.stats({kind=u.kind,mutation=u.mutation,upgrades={}},self.towerDefs,self.statDefs);cards[i]={id=u.id,kind=u.kind,mutation=u.mutation,cost=stats.Cost,stats=stats}
  else cards[i]={id="",kind="",mutation=""} end
 end end
 local towers={};for _,t in pairs(self.grid.towers) do
  self.milestones.refresh(t,self.config)
  table.insert(towers,{unitID=t.unitID,mutation=t.mutation,paidCost=t.paidCost,perks=t.perks,perkChoices=t.perkChoices,pendingMilestones=t.pendingMilestones,killDamage=t.killDamage or 0,id=t.id,owner=t.owner,kind=t.kind,x=t.x,z=t.z,hp=t.hp,wall=t.wall,level=t.level,xp=t.xp,nextXP=t.nextXP,points=t.points,stats=self:effectiveStats(t),baseStats=t.stats,incomeEarned=t.incomeEarned or 0,repairDone=t.repairDone or 0,upgrades=t.upgrades,targeting=t.targeting})
 end
 local profile=table.clone(self.enemyDefs.Walker);profile.Name="Walker"
 local path,mode,a,b=self.nav:route(self.grid:key(self.grid.spawn.x,self.grid.spawn.z),profile)
 local portalRoutes=service("RoutePreviewService").snapshot(self,{path=path,mode=mode,peaceTime=a,combatTime=b})
 local wallList={};for _,w in pairs(self.grid.walls) do table.insert(wallList,{id=w.id,owner=w.owner,x=w.x,z=w.z,kind=w.kind or "Wall",paidCost=w.paidCost,hp=w.hp,maxHP=w.maxHP,free=w.free,supportedTowerID=w.supportedTowerID}) end
 local decisions={};for _,e in pairs(self.enemies.units) do
  if #decisions<12 then table.insert(decisions,{id=e.id,kind=e.kind,mode=e.mode,target=e.targetID,peace=e.peaceTime,combat=e.combatTime}) end
 end
 local mini=self.minigames:snapshot(self.ownerID);local markers={};local allyMarkers={}
 for _,e in pairs(self.enemies.units) do if e.hp>0 then table.insert(markers,{x=e.x,z=e.z,kind=e.kind,nextKey=e.path and e.path[e.index]}) end end
 for _,ally in pairs(self.summons.units) do if ally.marching and ally.hp>0 then table.insert(allyMarkers,{x=ally.x,z=ally.z,kind=ally.kind,nextKey=ally.nextKey}) end end
 return {buildMode=self.buildModes[self.ownerID],terrain=self:terrainData(),terrainObjects=self.grid.terrainObjects or {},terrainKind=self.grid.terrainKind or "Field",mapSeed=self.grid.seed,portalSites=self.grid.portalSites,portalInterval=self.portals.interval,supplies=self.supplies:snapshot(),entryChoices=self:entryPreview(),loadout=cards,siege=self.siege and self.siege:snapshot(),time=self.time,realTime=self.realTime,speed=self.speed,autoSkip=self.autoSkip,nextWaveIn=nextWaveIn,activeWaves=activeWaves,completedWaves=self.completedWaves,canSendNext=self.waveService:canSendNext(),buildDuringWaves=self.config.BuildDuringWaves,milestoneInterval=self.config.MilestoneInterval,freeWallsRemaining=self.freeWallsRemaining,freeWallsTotal=self.config.FreeWalls,
 rallyReadyAt=self.rallyReadyAt,rallyCooldown=math.max(0,self.rallyReadyAt-self.time),waveEnemyTotal=self.waveService.totalLaunched,waveTotal=self.waveService.totalLaunched,
 allyMarkers=allyMarkers,allyNavBuilds=self.summons.nav.builds,coreShield=self.buffs.core and self.buffs.core.remaining or 0,buffs=self.buffs:snapshot(),minigames=mini,
 player={rallyReadyAt=self.rallyReadyAt,cameraMode=self.cameraModes[self.ownerID],sprinting=self.sprinting[self.ownerID],mini=mini,buffs=self.buffs:snapshot(),position=self.positions[self.ownerID]},enemyMarkers=markers,enemyPositions=markers,enemyGroups=markers,
 ownerID=self.ownerID,money=math.floor(self.money),health=self.health,phase=self.phase,wave=self.wave,
 waveCount=#self.waves,baseHealth=self.config.BaseHealth,remaining=self.waveService:remaining(),locked=self.locked,spawn=self.grid.spawn,goal=self.grid.goal,boundary=self.grid.boundary,
 towers=towers,walls=wallList,portalRoutes=portalRoutes,path=path or {},routeMode=mode,peaceTime=a,combatTime=b,message=self.message,
 kills=self.kills,leaks=self.leaks,enemyCount=self.enemies:count(),summonCount=(function() local n=0;for _ in pairs(self.summons.units) do n+=1 end;return n end)(),
 navRebuilds=self.nav.rebuilds,navMS=self.nav.lastMS,tickMS=self.lastTickMS,decisions=decisions,
 upcoming=self.waves[math.min(#self.waves,self.wave+1)]}
end
return Game
