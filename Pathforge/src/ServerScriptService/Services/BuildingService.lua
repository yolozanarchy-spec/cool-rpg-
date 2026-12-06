local Supplies=require(if script then script.Parent.Parent.Parent.ReplicatedStorage.Shared.BuildingDefinitions else "../../ReplicatedStorage/Shared/BuildingDefinitions")
local B={}
function B.new(game) return setmetatable({g=game},{__index=B}) end
function B:place(owner,kind,x,z,rotation,unit)
 local g=self.g;local grid=g.grid
 if not g.buildModes[owner] then return false,"Enter Build Mode first" end
 if not g:canBuild() then return false,"Building is unavailable" end
 if not grid:available(x,z) or grid:isMarker(x,z) then return false,"Invalid building cell" end
 local k=grid:key(x,z);local wall=grid.walls[k]
 local starts={};local allies={}
 if g.phase=="Combat" then for _,e in pairs(g.enemies.units) do if e.hp>0 then
  local ex,ez=math.floor(e.x+.5),math.floor(e.z+.5);local current=grid:key(ex,ez)
  if math.abs(e.x-x)<.75 and math.abs(e.z-z)<.75 then return false,"An enemy occupies this cell" end
  if (kind=="Wall" or kind=="Gate") and e.path and e.path[e.index]==k then return false,"An enemy is entering this cell" end
  table.insert(starts,current)
 end end end
 if g.phase=="Combat" then for _,ally in pairs(g.summons.units) do if ally.marching and ally.hp>0 then
  if math.abs(ally.x-x)<.75 and math.abs(ally.z-z)<.75 then return false,"An allied troop occupies this cell" end
  if (kind=="Wall" or kind=="Gate") and ally.nextKey==k then return false,"An allied troop is entering this cell" end
  table.insert(allies,grid:key(math.floor(ally.x+.5),math.floor(ally.z+.5)))
 end end end
 if grid.supplies[k] then return false,"A supply occupies this cell" end
 if Supplies.Types[kind] and kind~="Wall" and kind~="Gate" then return g.supplies:place(owner,kind,x,z,rotation) end
 if kind=="Wall" or kind=="Gate" then
  if wall or grid.towers[k] then return false,"Cell occupied" end
  if g.wallCount>=g.config.MaxWalls then return false,"Wall limit reached" end
  local free=kind=="Wall" and g.freeWallsRemaining>0
  local price=kind=="Gate" and Supplies.Types.Gate.Cost or g.config.WallCost
  if kind=="Gate" then local n=0;for _,w in pairs(grid.walls) do if w.kind=="Gate" then n+=1 end end;if n>=Supplies.Types.Gate.Limit then return false,"Gate limit reached" end end
  if not free and g.money<price then return false,"Not enough money" end
  local w={id=g:nextID(),kind=kind,paidCost=price,owner=owner,x=x,z=z,hp=g.config.WallHealth,maxHP=g.config.WallHealth,rotation=rotation or 0,free=free}
  grid.walls[k]=w
  if not grid:reachable(starts) or not grid:alliesReachable(allies) then grid.walls[k]=nil;return false,"Keep the entry, enemies and allied troops connected to the core" end
  if free then g.freeWallsRemaining-=1 else g.money-=price end;g.wallCount+=1;grid:touch();return true
 end
 local def=g.towerDefs[kind];if not def then return false,"Unknown tower" end
 if grid.towers[k] then return false,"Cell occupied" end
 if wall and wall.kind=="Gate" then return false,"Gates cannot support towers" end
 if wall and wall.owner~=owner then return false,"Not your wall" end
 if g.towerCount>=g.config.MaxTowers then return false,"Tower limit reached" end
 local mutation=unit and unit.mutation or ""
 local cost=g.mutations.cost(kind,mutation,g.towerDefs)
 if g.money<cost then return false,"Not enough money" end
 local t={id=g:nextID(),owner=owner,kind=kind,x=x,z=z,hp=def.Health,wall=wall~=nil,wallID=wall and wall.id,
  unitID=unit and unit.id,mutation=mutation,paidCost=cost,level=1,xp=0,nextXP=100,points=0,milestone=0,upgrades={},cooldown=0,summonClock=0,targeting="First",rotation=rotation or 0}
 t.stats=g.upgrade.stats(t,g.towerDefs,g.statDefs);t.hp=t.stats.Health;grid.towers[k]=t;if wall then wall.supportedTowerID=t.id end
 g.money-=cost;g.towerCount+=1;grid:touch();return true
end
function B:removeTower(k,reward)
 local g=self.g;local t=g.grid.towers[k];if not t then return end
 if reward then g.money+=math.floor((t.paidCost or g.towerDefs[t.kind].Cost)*g.config.SellFraction) end
 if g.grid.walls[k] then g.grid.walls[k].supportedTowerID=nil end
 g.grid.towers[k]=nil;g.towerCount-=1;g.summons:removeOwner(t.id);g.grid:touch()
end
function B:removeWall(k,reward)
 local g=self.g;local w=g.grid.walls[k];if not w then return end
 local t=g.grid.towers[k]
 if t then t.wall=false;t.wallID=nil;t.stats=g.upgrade.stats(t,g.towerDefs,g.statDefs) end
 if w.free then g.freeWallsRemaining=math.min(g.config.FreeWalls,g.freeWallsRemaining+1) elseif reward then g.money+=math.floor((w.paidCost or g.config.WallCost)*g.config.SellFraction) end
 g.grid.walls[k]=nil;g.wallCount-=1;g.grid:touch()
end
function B:damageWall(k,amount,authorizedSiege)
 -- Internal server API only. Never exposed as a RemoteEvent action.
 if authorizedSiege~=true or amount<=0 then return false end
 local w=self.g.grid.walls[k];if not w then return false end
 w.hp=math.max(0,w.hp-amount);if w.hp==0 then self:removeWall(k,false) end;return true
end
function B:sell(owner,x,z,wallOnly)
 local g=self.g;if not g.buildModes[owner] then return false,"Enter Build Mode first" end;if g.phase~="Preparation" then return false,"Sell during initial setup" end
 if not g.grid:available(x,z) then return false,"Invalid cell" end
 local k=g.grid:key(x,z);local obj=if wallOnly then g.grid.walls[k] else (g.grid.towers[k] or g.grid.walls[k])
 if not obj or obj.owner~=owner then return false,"Not your structure" end
 if not wallOnly and g.grid.towers[k] then self:removeTower(k,true) else self:removeWall(k,true) end;return true
end
function B:relocate(owner,x,z,toX,toZ)
 local g=self.g;local grid=g.grid
 if not g.buildModes[owner] then return false,"Enter Build Mode first" end
 if g.phase~="Preparation" then return false,"Relocate during initial setup" end
 if not grid:available(x,z) or not grid:available(toX,toZ) or grid:isMarker(toX,toZ) then return false,"Invalid destination" end
 local from=grid:key(x,z);local to=grid:key(toX,toZ);local t=grid.towers[from]
 if not t or t.owner~=owner then return false,"Not your tower" end
 if from==to then return false,"Choose a different cell" end
 if grid.towers[to] or grid.supplies[to] then return false,"Destination occupied" end
 local wall=grid.walls[to];if wall and wall.kind=="Gate" then return false,"Gates cannot support towers" end;if wall and wall.owner~=owner then return false,"Not your supporting wall" end
 if grid.walls[from] then grid.walls[from].supportedTowerID=nil end
 grid.towers[from]=nil;grid.towers[to]=t;t.x=toX;t.z=toZ;t.wall=wall~=nil;t.wallID=wall and wall.id
 if wall then wall.supportedTowerID=t.id end
 t.stats=g.upgrade.stats(t,g.towerDefs,g.statDefs)
 g.summons:removeOwner(t.id);grid:touch();return true,"Tower relocated without resetting progression"
end
function B:repair(owner,x,z)
 local g=self.g;if g.phase~="Preparation" or not g.grid:available(x,z) then return false,"Repair between waves" end
 local t=g.grid.towers[g.grid:key(x,z)];if not t or t.owner~=owner then return false,"Not your tower" end
 local cost=math.ceil((t.stats.Health-t.hp)*g.config.RepairCostPerHP)
 if not g.economy.spend(g,cost) then return false,"Not enough money" end
 t.hp=t.stats.Health;g.grid:touch();return true
end
return B
