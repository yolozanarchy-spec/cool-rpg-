local T={};T.__index=T
function T.new(g) return setmetatable({g=g},T) end
function T:update(dt)
 local g=self.g;local cell=g.config.CellSize
 for _,t in pairs(g.grid.towers) do
  local s=g:effectiveStats(t)
  if s.Regen then t.hp=math.min(s.Health,t.hp+s.Regen*dt) end
  if t.kind=="Banker" then
   local gain=s.Income*dt;t.incomeClock=(t.incomeClock or 0)+dt;if t.incomeClock>=1 then g:effect(t.x,t.z,t.x,t.z,"Income");t.incomeClock=0 end;g.money+=gain;t.incomeEarned=(t.incomeEarned or 0)+gain;g.upgrade.xp(t,gain*g.config.XP.Income*(1+(s.XPGeneration or 0))*g.buffs:factor("XP",t.id),g.config)
  elseif t.kind=="Engineer" then
   local targets={}
   for _,other in pairs(g.grid.towers) do
    if other~=t and other.hp<other.stats.Health and (other.x-t.x)^2+(other.z-t.z)^2<=(s.Range/cell)^2 then table.insert(targets,other) end
   end
   table.sort(targets,function(a,b) return a.hp/a.stats.Health<b.hp/b.stats.Health end)
   for i=1,math.min(#targets,s.RepairTargets) do
    local o=targets[i];local amount=math.min(o.stats.Health-o.hp,s.Repair*(1+s.Efficiency)*dt)
    local oldBucket=math.ceil(o.hp/math.max(1,o.stats.Health/4));o.hp+=amount
    if oldBucket~=math.ceil(o.hp/math.max(1,o.stats.Health/4)) then g.grid:touch() end
    t.repairDone=(t.repairDone or 0)+amount
    g.upgrade.xp(t,amount*g.config.XP.Repair*g.buffs:factor("XP",t.id),g.config)
    if amount>0 then
     g:effect(t.x,t.z,o.x,o.z,"Repair")
     if g.milestones and g.milestones.has(t,"overclock") then g.buffs:add({id="Overclock"..o.id,source="Engineer",target=o.id,stat="AttackSpeed",magnitude=.15,duration=3}) end
    end
   end
  elseif t.kind=="Summoner" or t.kind=="King" then
   t.summonClock-=dt;if t.summonClock<=0 then g.summons:spawn(t);t.summonClock=s.SummonInterval end
  else
   t.cooldown=math.max(0,t.cooldown-dt)
   if t.cooldown<=0 then
    local list=g.spatial:query(t.x,t.z,s.Range/cell)
    if s.MinRange then for i=#list,1,-1 do local e=list[i];if (e.x-t.x)^2+(e.z-t.z)^2<(s.MinRange/cell)^2 then table.remove(list,i) end end end
    table.sort(list,function(a,b)
     if t.targeting=="Strongest" then return a.hp>b.hp end
     if t.targeting=="Nearest" then return (a.x-t.x)^2+(a.z-t.z)^2<(b.x-t.x)^2+(b.z-t.z)^2 end
     return (a.path and (#a.path-a.index) or math.huge)<(b.path and (#b.path-b.index) or math.huge)
    end)
    local target=list[1]
    if target then
     local damage=s.Damage;local critical=(s.CritChance or 0)>g.random();if critical then damage*=s.CritDamage end
     g.combat.enemy(g,target,damage,t);t.cooldown=1/s.AttackSpeed
     g:effect(t.x,t.z,target.x,target.z,critical and "Critical" or t.kind)
     if t.kind=="Pyromancer" then
      for _,near in ipairs(g.spatial:query(target.x,target.z,s.SplashRadius/cell)) do
       if near~=target then g.combat.enemy(g,near,damage*.45,t) end
       g.statuses:burn(near,t,s.BurnDamage,s.BurnDuration)
      end
     elseif t.kind=="Cryomancer" then g.statuses:chill(target,s.FreezeDuration)
     elseif t.kind=="Artillery" then
      for _,near in ipairs(g.spatial:query(target.x,target.z,s.SplashRadius/cell)) do if near~=target then g.combat.enemy(g,near,damage,t) end end
     elseif t.kind=="Tesla" then
      local at=target;local seen={[target.id]=true}
      for hop=2,s.ChainTargets do
       local nextEnemy=nil;local best=math.huge
       for _,candidate in ipairs(g.spatial:query(at.x,at.z,s.ChainRange/cell)) do local d=(candidate.x-at.x)^2+(candidate.z-at.z)^2
        if not seen[candidate.id] and d<best then nextEnemy=candidate;best=d end
       end
       if not nextEnemy then break end
       seen[nextEnemy.id]=true;g.combat.enemy(g,nextEnemy,damage*.7^(hop-1),t);g:effect(at.x,at.z,nextEnemy.x,nextEnemy.z,"Chain");at=nextEnemy
      end
     end
     local M=g.milestones;t.shots=(t.shots or 0)+1
     if M and M.has(t,"volley") and t.shots%4==0 then g.combat.enemy(g,target,damage,t) end
     if M and M.has(t,"frost") then target.slowUntil=g.time+1.5;target.slowFactor=.6 end
     if M and M.has(t,"splash") then
      for _,near in ipairs(g.spatial:query(target.x,target.z,8/cell)) do if near~=target then g.combat.enemy(g,near,damage*.6,t) end end
     end
     if M and M.has(t,"chain") then
      local at=target;local seen={[target.id]=true}
      for _=1,3 do
       local nextEnemy=nil;local best=math.huge
       for _,candidate in ipairs(g.spatial:query(at.x,at.z,12/cell)) do
        local d=(candidate.x-at.x)^2+(candidate.z-at.z)^2
        if not seen[candidate.id] and d<best then nextEnemy=candidate;best=d end
       end
       if not nextEnemy then break end
       seen[nextEnemy.id]=true;g.combat.enemy(g,nextEnemy,damage*.4,t);g:effect(at.x,at.z,nextEnemy.x,nextEnemy.z,"Chain");at=nextEnemy
      end
     end
     if (s.Knockback or 0)>0 then target.slowUntil=g.time+.6;target.slowFactor=1/(1+s.Knockback*.2) end
     local cleave=s.Cleave or 0;local penetration=s.Penetration or 0
     local dx,dz=target.x-t.x,target.z-t.z;local length=math.sqrt(dx*dx+dz*dz)
     for i=2,#list do
      local other=list[i];local hit=false
      if cleave>0 and (other.x-target.x)^2+(other.z-target.z)^2<4 then hit=true;cleave-=1 end
      if penetration>0 and length>0 then
       local projection=((other.x-t.x)*dx+(other.z-t.z)*dz)/length
       local cross=math.abs((other.x-t.x)*dz-(other.z-t.z)*dx)/length
       if projection>=length and cross<.7 then hit=true;penetration-=1 end
      end
      if hit then g.combat.enemy(g,other,damage*.6,t) end
     end
    end
   end
  end
 end
end
return T
