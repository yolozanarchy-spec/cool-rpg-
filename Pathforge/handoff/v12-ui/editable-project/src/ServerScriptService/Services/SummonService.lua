local Royal=require(if script then script.Parent.Parent.Parent.ReplicatedStorage.Shared.RoyalUnitDefinitions else "../../ReplicatedStorage/Shared/RoyalUnitDefinitions")
local G=require(if script then script.Parent.Parent.Parent.ReplicatedStorage.Shared.GridUtilities else "../../ReplicatedStorage/Shared/GridUtilities")
local Navigation=require(if script then script.Parent.AlliedNavigationService else "./AlliedNavigationService")
local S={};S.__index=S
function S.new(g) return setmetatable({g=g,units={},nav=Navigation.new(g)},S) end
function S:removeOwner(id) for k,s in pairs(self.units) do if s.ownerID==id then self.units[k]=nil end end end
function S:count(id) local n=0;for _,s in pairs(self.units) do if s.ownerID==id and s.hp>0 then n+=1 end end;return n end
function S:marchingCount() local n=0;for _,s in pairs(self.units) do if s.marching and s.hp>0 then n+=1 end end;return n end
function S:spawn(t)
 local g=self.g;local stats=g:effectiveStats(t)
 if self:count(t.id)>=math.min(g.config.MaxSummonsPerTower,stats.SummonLimit) then return false end
 local royal=t.kind=="King";local kind="Sentinel";local def=nil
 if royal then
  if self:marchingCount()>=(g.config.MaxMarchingAllies or 36) then return false end
  t.rosterIndex=(t.rosterIndex or 0)%#Royal.Order+1;kind=Royal.Order[t.rosterIndex];def=Royal.Types[kind]
 end
 local id=g:nextID();local scale=def and def.Health or 1;local hp=stats.SummonHealth*scale
 self.units[id]={id=id,ownerID=t.id,kind=kind,marching=royal,healthScale=scale,armour=def and def.Armour or 0,
  x=royal and g.grid.goal.x or t.x,z=royal and g.grid.goal.z or t.z,hp=hp,maxHP=hp,cooldown=0}
 return true
end
local function move(s,x,z,speed,dt)
 local dx,dz=x-s.x,z-s.z;local distance=math.sqrt(dx*dx+dz*dz)
 if distance<.00001 then return true end
 local step=math.min(distance,speed*dt);s.x+=dx/distance*step;s.z+=dz/distance*step
 return step>=distance-.00001
end
function S:march(s,owner,stats,dt)
 local g=self.g;local cell=g.config.CellSize;local def=Royal.Types[s.kind]
 local target=nil;local best=math.huge
 for _,e in ipairs(g.spatial:query(s.x,s.z,stats.Range/cell)) do local d=(e.x-s.x)^2+(e.z-s.z)^2;if d<best then best=d;target=e end end
 local radius=stats.Range*def.Range/cell;s.attacking=target~=nil and best<=radius*radius
 if s.attacking then
  s.attackX=target.x;s.attackZ=target.z
  if s.cooldown<=0 then
   g.combat.enemy(g,target,stats.SummonDamage*def.Damage,owner)
   g:effect(s.x,s.z,target.x,target.z,s.kind=="RoyalArcher" and "RoyalShot" or "Summon")
   s.cooldown=1/(stats.SummonAttackSpeed*def.AttackSpeed)
  end
  return
 end
 local speed=stats.SummonSpeed*def.Speed/cell*g.supplies:speed(s.x,s.z)
 -- Finish a cardinal waypoint before changing route; never cut across wall corners.
 if s.nextKey then
  local here=g.grid:key(math.floor(s.x+.5),math.floor(s.z+.5))
  if g.supplies:peer(here)==s.nextKey then if g.supplies:teleport(s,here,s.nextKey) then s.nextKey=nil end;return end
  if not self.nav:walkable(s.nextKey) then s.nextKey=nil
  else local x,z=G.coords(s.nextKey,g.grid.n);if move(s,x,z,speed,dt) then s.nextKey=nil end;return end
 end
 local x=math.clamp(math.floor(s.x+.5),1,g.grid.n);local z=math.clamp(math.floor(s.z+.5),1,g.grid.n)
 local from=g.grid:key(x,z);local entry=g.grid:key(g.grid.spawn.x,g.grid.spawn.z)
 if math.abs(s.x-x)+math.abs(s.z-z)>.001 then move(s,x,z,speed,dt);return end
 local destination=entry
 if not target then local distance=math.huge;for _,p in ipairs(g.portals:active()) do local d=(p.x-s.x)^2+(p.z-s.z)^2;if d<distance then distance=d;destination=g.grid:key(p.x,p.z) end end end
 if target then destination=g.grid:key(math.clamp(math.floor(target.x+.5),1,g.grid.n),math.clamp(math.floor(target.z+.5),1,g.grid.n)) end
 if target and from==destination then move(s,target.x,target.z,speed,dt);return end
 s.nextKey=self.nav:nextKey(from,destination) or self.nav:nextKey(from,entry)
 if s.nextKey and g.supplies:peer(from)==s.nextKey then if g.supplies:teleport(s,from,s.nextKey) then s.nextKey=nil end;return end
 if s.nextKey then local nx,nz=G.coords(s.nextKey,g.grid.n);if move(s,nx,nz,speed,dt) then s.nextKey=nil end end
end
function S:update(dt)
 local g=self.g;local cell=g.config.CellSize;local owners={}
 for _,t in pairs(g.grid.towers) do owners[t.id]=t end
 self.nav:beginStep()
 if self:marchingCount()>0 then self.nav:field(g.grid:key(g.grid.spawn.x,g.grid.spawn.z)) end
 for id,s in pairs(self.units) do
  local owner=owners[s.ownerID]
  if not owner or s.hp<=0 then if s.hp<=0 then g:effect(s.x,s.z,s.x,s.z,"AllyDeath") end;self.units[id]=nil;continue end
  local stats=g:effectiveStats(owner);s.cooldown=math.max(0,s.cooldown-dt)
  if s.marching then self:march(s,owner,stats,dt);continue end
  local nearby=g.spatial:query(owner.x,owner.z,stats.Range/cell);local target=nil;local best=math.huge
  for _,e in ipairs(nearby) do local d=(e.x-s.x)^2+(e.z-s.z)^2;if d<best then best=d;target=e end end
  local tx,tz=owner.x,owner.z;if target then tx=target.x;tz=target.z end
  local distance=math.sqrt((tx-s.x)^2+(tz-s.z)^2);s.attacking=target~=nil and distance<1.1
  if s.attacking then
   s.attackX=target.x;s.attackZ=target.z
   if s.cooldown<=0 then g.combat.enemy(g,target,stats.SummonDamage,owner);g:effect(s.x,s.z,target.x,target.z,"Summon");s.cooldown=1/stats.SummonAttackSpeed end
  elseif distance>.2 then move(s,tx,tz,stats.SummonSpeed/cell,dt) end
 end
end
return S
