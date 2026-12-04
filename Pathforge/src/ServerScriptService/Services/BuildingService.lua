local B={}
function B.new(game) return setmetatable({g=game},{__index=B}) end
function B:place(owner,kind,x,z,rotation)
 local g=self.g;local grid=g.grid
 if g.phase~="Preparation" then return false,"Build between waves" end
 if not grid:available(x,z) or grid:isMarker(x,z) then return false,"Invalid building cell" end
 local k=grid:key(x,z);local wall=grid.walls[k]
 if kind=="Wall" then
  if wall or grid.towers[k] then return false,"Cell occupied" end
  if g.wallCount>=g.config.MaxWalls then return false,"Wall limit reached" end
  if g.money<g.config.WallCost then return false,"Not enough money" end
  local w={id=g:nextID(),owner=owner,x=x,z=z,hp=g.config.WallHealth,maxHP=g.config.WallHealth,rotation=rotation or 0}
  grid.walls[k]=w
  if not grid:reachable() then grid.walls[k]=nil;return false,"Keep an open route to the core" end
  g.money-=g.config.WallCost;g.wallCount+=1;grid:touch();return true
 end
 local def=g.towerDefs[kind];if not def then return false,"Unknown tower" end
 if grid.towers[k] then return false,"Cell occupied" end
 if wall and wall.owner~=owner then return false,"Not your wall" end
 if g.towerCount>=g.config.MaxTowers then return false,"Tower limit reached" end
 if g.money<def.Cost then return false,"Not enough money" end
 local t={id=g:nextID(),owner=owner,kind=kind,x=x,z=z,hp=def.Health,wall=wall~=nil,wallID=wall and wall.id,
  level=1,xp=0,nextXP=100,points=0,milestone=0,upgrades={},cooldown=0,summonClock=0,targeting="First",rotation=rotation or 0}
 t.stats=g.upgrade.stats(t,g.towerDefs,g.statDefs);grid.towers[k]=t;if wall then wall.supportedTowerID=t.id end
 g.money-=def.Cost;g.towerCount+=1;grid:touch();return true
end
function B:removeTower(k,reward)
 local g=self.g;local t=g.grid.towers[k];if not t then return end
 if reward then g.money+=math.floor(g.towerDefs[t.kind].Cost*g.config.SellFraction) end
 if g.grid.walls[k] then g.grid.walls[k].supportedTowerID=nil end
 g.grid.towers[k]=nil;g.towerCount-=1;g.summons:removeOwner(t.id);g.grid:touch()
end
function B:removeWall(k,reward)
 local g=self.g;local w=g.grid.walls[k];if not w then return end
 local t=g.grid.towers[k]
 if t then t.wall=false;t.wallID=nil;t.stats=g.upgrade.stats(t,g.towerDefs,g.statDefs) end
 if reward then g.money+=math.floor(g.config.WallCost*g.config.SellFraction) end
 g.grid.walls[k]=nil;g.wallCount-=1;g.grid:touch()
end
function B:damageWall(k,amount,authorizedSiege)
 -- Internal server API only. Never exposed as a RemoteEvent action.
 if authorizedSiege~=true or amount<=0 then return false end
 local w=self.g.grid.walls[k];if not w then return false end
 w.hp=math.max(0,w.hp-amount);if w.hp==0 then self:removeWall(k,false) end;return true
end
function B:sell(owner,x,z,wallOnly)
 local g=self.g;if g.phase~="Preparation" then return false,"Sell between waves" end
 if not g.grid:available(x,z) then return false,"Invalid cell" end
 local k=g.grid:key(x,z);local obj=if wallOnly then g.grid.walls[k] else (g.grid.towers[k] or g.grid.walls[k])
 if not obj or obj.owner~=owner then return false,"Not your structure" end
 if not wallOnly and g.grid.towers[k] then self:removeTower(k,true) else self:removeWall(k,true) end;return true
end
function B:repair(owner,x,z)
 local g=self.g;if g.phase~="Preparation" or not g.grid:available(x,z) then return false,"Repair between waves" end
 local t=g.grid.towers[g.grid:key(x,z)];if not t or t.owner~=owner then return false,"Not your tower" end
 local cost=math.ceil((t.stats.Health-t.hp)*g.config.RepairCostPerHP)
 if not g.economy.spend(g,cost) then return false,"Not enough money" end
 t.hp=t.stats.Health;g.grid:touch();return true
end
return B
