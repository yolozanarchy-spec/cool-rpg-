-- Server-owned temporary effects. A source ID replaces itself instead of multiplying.
local B={};B.__index=B
function B.new(g) return setmetatable({g=g,active={},core=nil},B) end
function B:add(data)
 if type(data)~="table" or type(data.id)~="string" or type(data.stat)~="string" then return false end
 local cap=self.g.config.BuffCaps[data.stat]
 if not cap or type(data.magnitude)~="number" or data.magnitude~=data.magnitude or type(data.duration)~="number" or data.duration~=data.duration or data.duration<=0 then return false end
 local b={id=data.id,source=data.source or data.id,target=data.target or "AllTowers",stat=data.stat,
 magnitude=math.clamp(data.magnitude,0,cap),duration=math.min(data.duration,120),stacking="Replace",expiresAt=self.g.time+math.min(data.duration,120)}
 self.active[b.id]=b;return true
end
function B:factor(stat,target)
 local amount=0
 for _,b in pairs(self.active) do if b.expiresAt>self.g.time and b.stat==stat then
  local applies=b.target=="AllTowers" or b.target==target or (type(b.target)=="table" and b.target[target]==true)
  if applies then amount+=b.magnitude end
 end end
 return 1+math.min(amount,self.g.config.BuffCaps[stat] or 1)
end
function B:apply(t)
 local s=table.clone(t.stats)
 local mappings={Damage="Damage",AttackSpeed="AttackSpeed",Range="Range",Repair="Repair",Income="Income",SummonDamage="Damage",SummonAttackSpeed="AttackSpeed"}
 for field,stat in pairs(mappings) do if s[field] then s[field]*=self:factor(stat,t.id) end end
 return s
end
function B:shield(amount,duration,source)
 if type(amount)~="number" or type(duration)~="number" or amount~=amount or duration~=duration or duration<=0 then return false end
 self.core={id="CoreShield",source=source or "CoreCharging",target="Core",stat="CoreShield",magnitude=math.clamp(amount,0,15),remaining=math.clamp(amount,0,15),duration=math.min(duration,60),stacking="Replace",expiresAt=self.g.time+math.min(duration,60)}
 return true
end
function B:absorb(amount)
 self:update()
 if not self.core then return amount end
 local spent=math.min(amount,self.core.remaining);self.core.remaining-=spent
 if self.core.remaining<=0 then self.core=nil end
 return amount-spent
end
function B:update()
 for id,b in pairs(self.active) do if b.expiresAt<=self.g.time then self.active[id]=nil end end
 if self.core and self.core.expiresAt<=self.g.time then self.core=nil end
end
function B:clear() self.active={};self.core=nil end
function B:snapshot()
 local list={}
 for _,b in pairs(self.active) do local copy=table.clone(b);copy.remaining=math.max(0,b.expiresAt-self.g.time);table.insert(list,copy) end
 if self.core then local copy=table.clone(self.core);copy.seconds=math.max(0,copy.expiresAt-self.g.time);table.insert(list,copy) end
 table.sort(list,function(a,b) return a.id<b.id end);return list
end
return B
