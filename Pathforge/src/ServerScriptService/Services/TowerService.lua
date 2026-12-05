local T={};T.__index=T
function T.new(g) return setmetatable({g=g},T) end
function T:update(dt)
 local g=self.g;local cell=g.config.CellSize
 for _,t in pairs(g.grid.towers) do
  local s=g:effectiveStats(t)
  if s.Regen then t.hp=math.min(s.Health,t.hp+s.Regen*dt) end
  if t.kind=="Banker" then
   local gain=s.Income*dt;g.money+=gain;t.incomeEarned=(t.incomeEarned or 0)+gain;g.upgrade.xp(t,gain*g.config.XP.Income*(1+(s.XPGeneration or 0))*g.buffs:factor("XP",t.id),g.config)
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
    if amount>0 then g:effect(t.x,t.z,o.x,o.z,"Repair") end
   end
  elseif t.kind=="Summoner" then
   t.summonClock-=dt;if t.summonClock<=0 then g.summons:spawn(t);t.summonClock=s.SummonInterval end
  else
   t.cooldown=math.max(0,t.cooldown-dt)
   if t.cooldown<=0 then
    local list=g.spatial:query(t.x,t.z,s.Range/cell)
    table.sort(list,function(a,b)
     if t.targeting=="Strongest" then return a.hp>b.hp end
     if t.targeting=="Nearest" then return (a.x-t.x)^2+(a.z-t.z)^2<(b.x-t.x)^2+(b.z-t.z)^2 end
     return (a.path and (#a.path-a.index) or math.huge)<(b.path and (#b.path-b.index) or math.huge)
    end)
    local target=list[1]
    if target then
     local damage=s.Damage;if (s.CritChance or 0)>g.random() then damage*=s.CritDamage end
     g.combat.enemy(g,target,damage,t);t.cooldown=1/s.AttackSpeed
     g:effect(t.x,t.z,target.x,target.z,t.kind)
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
