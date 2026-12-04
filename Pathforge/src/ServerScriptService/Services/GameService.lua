local function shared(name) return require(if script then script.Parent.Parent.Parent.ReplicatedStorage.Shared[name] else "../../ReplicatedStorage/Shared/"..name) end
local function service(name) return require(if script then script.Parent[name] else "./"..name) end
local Config=shared("Config");local Grid=service("GridService");local Nav=service("NavigationService")
local Game={};Game.__index=Game
function Game.new(ownerID,overrides)
 local self=setmetatable({},Game);self.config=table.clone(Config)
 for k,v in pairs(overrides or {}) do self.config[k]=v end
 self.ownerID=ownerID;self.serial=0;self.random=math.random
 self.towerDefs=shared("TowerDefinitions");self.enemyDefs=shared("EnemyDefinitions");self.statDefs=shared("StatDefinitions");self.waves=shared("WaveDefinitions")
 self.upgrade=service("UpgradeService");self.economy=service("EconomyService");self.combat=service("CombatService");self:reset();return self
end
function Game:nextID() self.serial+=1;return self.serial end
function Game:effect(x,z,tx,tz,kind) if #self.effects<100 then table.insert(self.effects,{x=x,z=z,tx=tx,tz=tz,kind=kind}) end end
function Game:reset()
 self.grid=Grid.new(self.config);self.nav=Nav.new(self.grid,self.config)
 self.money=self.config.StartMoney;self.health=self.config.BaseHealth;self.phase="Preparation";self.wave=0;self.locked=false
 self.wallCount=0;self.towerCount=0;self.kills=0;self.leaks=0;self.time=0;self.effects={};self.lastTickMS=0
 self.message="Choose your route. Build your defense. Start when ready."
 self.spatial=service("SpatialService").new();self.building=service("BuildingService").new(self)
 self.enemies=service("EnemyService").new(self);self.summons=service("SummonService").new(self)
 self.towers=service("TowerService").new(self);self.waveService=service("WaveService").new(self)
end
function Game:layout(action,p)
 local grid=self.grid
 if self.locked or self.phase~="Preparation" then return false,"Layout locked after wave one starts" end
 if action=="boundary" then
  if not table.find({"North","South","East","West"},p.side) then return false,"Unknown boundary" end
  local previous=grid.boundary;grid.boundary=p.side
  local valid=grid:reachable()
  for _,objects in ipairs({grid.walls,grid.towers}) do for _,obj in pairs(objects) do if grid:blocked(obj.x,obj.z) then valid=false end end end
  if not valid then grid.boundary=previous;return false,"Boundary would block an entry, goal, or structure" end
 else
  if not grid:available(p.x,p.z) then return false,"Invalid marker cell" end
  local k=grid:key(p.x,p.z)
  if grid.walls[k] or grid.towers[k] then return false,"Marker overlaps a structure" end
  if action=="spawn" and not grid:entry(p.x,p.z) then return false,"Choose a marked entry along an open edge" end
  local other=if action=="spawn" then grid.goal else grid.spawn
  if math.abs(other.x-p.x)+math.abs(other.z-p.z)<self.config.MinSeparation then return false,"Spawn and core must be farther apart" end
  local old=grid[action];grid[action]={x=p.x,z=p.z}
  if not grid:reachable() then grid[action]=old;return false,"No permanent route remains" end
 end
 grid:touch();return true
end
function Game:action(owner,action,p)
 if owner~=self.ownerID then return false,"Spectator: only the defender can build" end
 if type(action)~="string" or type(p)~="table" then return false,"Invalid request" end
 if action=="restart" then if self.phase~="Victory" and self.phase~="Defeat" then return false,"Finish the match before restarting" end;self:reset();return true end
 if self.phase=="Victory" or self.phase=="Defeat" then return false,"Restart to build again" end
 if action=="place" then
  local rotation=if type(p.rotation)=="number" and p.rotation==p.rotation and math.abs(p.rotation)<10000 then math.floor(p.rotation/90)*90 else 0
  return self.building:place(owner,p.kind,p.x,p.z,rotation)
 elseif action=="sell" then return self.building:sell(owner,p.x,p.z,p.wallOnly==true)
 elseif action=="repair" then return self.building:repair(owner,p.x,p.z)
 elseif action=="start" then return self.waveService:start()
 elseif action=="spawn" or action=="goal" or action=="boundary" then return self:layout(action,p)
 elseif action=="upgrade" or action=="target" then
  if self.phase~="Preparation" or not self.grid:available(p.x,p.z) then return false,"Modify towers between waves" end
  local t=self.grid.towers[self.grid:key(p.x,p.z)]
  if not t or t.owner~=owner then return false,"Not your tower" end
  if action=="target" then
   if not table.find({"First","Nearest","Strongest"},p.mode) then return false,"Unknown target mode" end;t.targeting=p.mode;return true
  end
  local ok,msg=self.upgrade.spend(t,p.stat,self.towerDefs,self.statDefs);if ok then self.grid:touch() end;return ok,msg
 end
 return false,"Unknown action"
end
function Game:update(dt)
 if self.phase~="Combat" then return end
 local started=os.clock();self.time+=dt;self.spatial:rebuild(self.enemies.units)
 self.towers:update(dt);self.summons:update(dt);self.enemies:update(dt)
 if self.health<=0 then self.phase="Defeat";self.message="The core has fallen. Try a new maze." else self.waveService:update(dt) end
 self.lastTickMS=(os.clock()-started)*1000
end
function Game:snapshot()
 local towers={};for _,t in pairs(self.grid.towers) do
  table.insert(towers,{id=t.id,owner=t.owner,kind=t.kind,x=t.x,z=t.z,hp=t.hp,wall=t.wall,level=t.level,xp=t.xp,nextXP=t.nextXP,points=t.points,stats=t.stats,upgrades=t.upgrades,targeting=t.targeting})
 end
 local profile=table.clone(self.enemyDefs.Walker);profile.Name="Walker"
 local path,mode,a,b=self.nav:route(self.grid:key(self.grid.spawn.x,self.grid.spawn.z),profile)
 local wallList={};for _,w in pairs(self.grid.walls) do table.insert(wallList,{id=w.id,owner=w.owner,x=w.x,z=w.z,hp=w.hp,maxHP=w.maxHP,supportedTowerID=w.supportedTowerID}) end
 local decisions={};for _,e in pairs(self.enemies.units) do
  if #decisions<12 then table.insert(decisions,{id=e.id,kind=e.kind,mode=e.mode,target=e.targetID,peace=e.peaceTime,combat=e.combatTime}) end
 end
 return {ownerID=self.ownerID,money=math.floor(self.money),health=self.health,phase=self.phase,wave=self.wave,
 waveCount=#self.waves,baseHealth=self.config.BaseHealth,remaining=self.waveService:remaining(),locked=self.locked,spawn=self.grid.spawn,goal=self.grid.goal,boundary=self.grid.boundary,
 towers=towers,walls=wallList,path=path or {},routeMode=mode,peaceTime=a,combatTime=b,message=self.message,
 kills=self.kills,leaks=self.leaks,enemyCount=self.enemies:count(),summonCount=(function() local n=0;for _ in pairs(self.summons.units) do n+=1 end;return n end)(),
 navRebuilds=self.nav.rebuilds,navMS=self.nav.lastMS,tickMS=self.lastTickMS,decisions=decisions,
 upcoming=self.waves[math.min(#self.waves,self.wave+1)]}
end
return Game
