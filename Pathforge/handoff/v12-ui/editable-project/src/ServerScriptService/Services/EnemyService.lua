local G=require(if script then script.Parent.Parent.Parent.ReplicatedStorage.Shared.GridUtilities else "../../ReplicatedStorage/Shared/GridUtilities")
local E={};E.__index=E
function E.new(g) return setmetatable({g=g,units={}},E) end
function E:spawn(kind,multiplier,waveID)
 local g=self.g;local d=g.enemyDefs[kind];local id=g:nextID();local profile=table.clone(d);profile.Name=kind
 local hp=d.Health*(multiplier or 1);local entry=g.portals and g.portals:nextSpawn() or g.grid.spawn
 self.units[id]={id=id,kind=kind,waveID=waveID,spawnX=entry.x,spawnZ=entry.z,x=entry.x,z=entry.z,hp=hp,maxHP=hp,profile=profile,reward=d.Reward*(multiplier or 1),
 cooldown=0,path=nil,index=2,decision=0,navVersion=-1,mode="Combat",boss=(multiplier or 1)>1,stuck=0}
end
function E:count() local n=0;for _,e in pairs(self.units) do if e.hp>0 then n+=1 end end;return n end
function E:update(dt)
 local g=self.g;local cell=g.config.CellSize
 for id,e in pairs(self.units) do
  if e.hp<=0 then self.units[id]=nil;continue end
  local p=e.profile;e.cooldown=math.max(0,e.cooldown-dt);e.decision-=dt
  if (e.frozenUntil or 0)>g.time then continue end
  if p.Healing then for _,other in ipairs(g.spatial:query(e.x,e.z,p.HealRange/cell)) do if other~=e then local old=other.hp;other.hp=math.min(other.maxHP,other.hp+p.Healing*dt)
   if other.hp>old and g.time>=(e.healFxAt or 0) then g:effect(e.x,e.z,other.x,other.z,"Heal");e.healFxAt=g.time+1 end end end end
  -- Keep obstruction/summon targets until they die or leave engagement range.
  local friend=e.friendID and g.summons.units[e.friendID]
  if friend and (friend.hp<=0 or (friend.x-e.x)^2+(friend.z-e.z)^2>1.5) then friend=nil;e.friendID=nil end
  if not friend then for sid,s in pairs(g.summons.units) do if s.hp>0 and (s.x-e.x)^2+(s.z-e.z)^2<1 then friend=s;e.friendID=sid;break end end end
  if friend then if e.cooldown<=0 then friend.hp-=math.max(1,p.Damage-(friend.armour or 0));e.cooldown=1/p.AttackSpeed end;continue end
  -- Berserkers persistently engage adjacent vulnerable towers, even off their corridor.
  if e.kind=="Berserker" then
   local victim=nil
   for _,tower in pairs(g.grid.towers) do
    if not tower.wall and (tower.x-e.x)^2+(tower.z-e.z)^2<=1.1 then
     if tower.id==e.targetID then victim=tower;break end
     if not victim or tower.hp<victim.hp then victim=tower end
    end
   end
   if victim then
    e.targetID=victim.id
    if e.cooldown<=0 then g.combat.tower(g,victim,p.Damage);e.cooldown=1/p.AttackSpeed end
    continue
   end
  end
  local centered=math.abs(e.x-math.floor(e.x+.5))<.01 and math.abs(e.z-math.floor(e.z+.5))<.01
  if not e.path or (centered and (e.navVersion~=g.grid.version or e.decision<=0)) then
   local start=g.grid:key(math.clamp(math.floor(e.x+.5),1,g.grid.n),math.clamp(math.floor(e.z+.5),1,g.grid.n))
   e.path,e.mode,e.peaceTime,e.combatTime=g.nav:route(start,p);e.index=2;e.navVersion=g.grid.version;e.decision=g.config.DecisionCooldown
  end
  if not e.path then e.stuck+=dt;e.decision=0;continue end
  local nextKey=e.path[e.index]
  if not nextKey then
   g:damageCore(p.BaseDamage*(e.boss and 3 or 1));self.units[id]=nil;g.leaks+=1;continue
  end
  local tower=g.grid.towers[nextKey]
  if tower and not tower.wall then
   e.targetID=tower.id
   if e.cooldown<=0 then g.combat.tower(g,tower,p.Damage);e.cooldown=1/p.AttackSpeed;g:effect(e.x,e.z,tower.x,tower.z,"Enemy") end
   continue
  end
  e.targetID=nil
  local nx,nz=G.coords(nextKey,g.grid.n)
  if g.grid.walls[nextKey] or not g.grid:available(nx,nz) then e.path=nil;continue end
  local dx,dz=nx-e.x,nz-e.z;local distance=math.sqrt(dx*dx+dz*dz)
  local slow=if (e.slowUntil or 0)>g.time then e.slowFactor else 1
  local step=p.Speed/cell*dt*slow
  if distance<=step then e.x=nx;e.z=nz;e.index+=1 else e.x+=dx/distance*step;e.z+=dz/distance*step end
 end
end
return E
