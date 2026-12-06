local S={};S.__index=S
function S.new(g) return setmetatable({g=g,units={}},S) end
function S:removeOwner(id) for k,s in pairs(self.units) do if s.ownerID==id then self.units[k]=nil end end end
function S:count(id) local n=0;for _,s in pairs(self.units) do if s.ownerID==id and s.hp>0 then n+=1 end end;return n end
function S:spawn(t)
 local g=self.g;local s=g:effectiveStats(t)
 if self:count(t.id)>=math.min(g.config.MaxSummonsPerTower,s.SummonLimit) then return end
 local id=g:nextID();self.units[id]={id=id,ownerID=t.id,x=t.x,z=t.z,hp=s.SummonHealth,maxHP=s.SummonHealth,cooldown=0}
end
function S:update(dt)
 local g=self.g;local cell=g.config.CellSize
 for id,s in pairs(self.units) do
  local owner=nil;for _,t in pairs(g.grid.towers) do if t.id==s.ownerID then owner=t;break end end
  if not owner or s.hp<=0 then self.units[id]=nil;continue end
  local stats=g:effectiveStats(owner)
  local nearby=g.spatial:query(owner.x,owner.z,stats.Range/cell);local target=nil;local best=math.huge
  for _,e in ipairs(nearby) do local d=(e.x-s.x)^2+(e.z-s.z)^2;if d<best then best=d;target=e end end
  s.cooldown=math.max(0,s.cooldown-dt)
  local tx,tz=owner.x,owner.z;if target then tx=target.x;tz=target.z end
  local dx,dz=tx-s.x,tz-s.z;local distance=math.sqrt(dx*dx+dz*dz)
  if target and distance<1.1 then
   if s.cooldown<=0 then g.combat.enemy(g,target,stats.SummonDamage,owner);g:effect(s.x,s.z,target.x,target.z,"Summon");s.cooldown=1/stats.SummonAttackSpeed end
  elseif distance>.2 then local step=math.min(distance,stats.SummonSpeed/cell*dt);s.x+=dx/distance*step;s.z+=dz/distance*step end
 end
end
return S
