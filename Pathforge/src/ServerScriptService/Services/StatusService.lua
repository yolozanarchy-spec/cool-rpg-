-- Bounded central effects; repeated hits refresh a source instead of stacking it.
local S={};S.__index=S
function S.new(g) return setmetatable({g=g},S) end
function S:burn(e,t,damage,duration)
 e.burns=e.burns or {}
 if not e.burns[t.id] then local count=0;for _ in pairs(e.burns) do count+=1 end;if count>=4 then return end end
 e.burns[t.id]={source=t,damage=damage,expires=self.g.time+duration}
end
function S:chill(e,duration)
 local now=self.g.time
 e.slowUntil=math.max(e.slowUntil or 0,now+2);e.slowFactor=.65
 if now<(e.freezeImmuneUntil or 0) then return end
 e.chillStacks=now<(e.chillUntil or 0) and (e.chillStacks or 0)+1 or 1;e.chillUntil=now+4
 if e.chillStacks>=3 then e.chillStacks=0;e.frozenUntil=now+duration;e.freezeImmuneUntil=e.frozenUntil+4 end
end
function S:update(dt)
 local g=self.g
 for _,e in pairs(g.enemies.units) do if e.hp>0 then
  for id,b in pairs(e.burns or {}) do
   if b.expires<=g.time then e.burns[id]=nil else g.combat.enemy(g,e,b.damage*dt,b.source) end
  end
 end end
end
return S
