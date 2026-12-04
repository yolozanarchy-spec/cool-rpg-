-- Rebuilt once per simulation step. Positions and radii use grid-cell units.
local S={};S.__index=S
function S.new() return setmetatable({buckets={},size=4},S) end
function S:rebuild(entities)
 self.buckets={}
 for _,e in pairs(entities) do if e.hp>0 then
  local k=math.floor(e.x/self.size)..":"..math.floor(e.z/self.size)
  local b=self.buckets[k] or {};self.buckets[k]=b;table.insert(b,e)
 end end
end
function S:query(x,z,radius)
 local out={};local s=self.size
 for bx=math.floor((x-radius)/s),math.floor((x+radius)/s) do for bz=math.floor((z-radius)/s),math.floor((z+radius)/s) do
  for _,e in ipairs(self.buckets[bx..":"..bz] or {}) do
   if e.hp>0 and (e.x-x)^2+(e.z-z)^2<=radius*radius then table.insert(out,e) end
  end
 end end
 return out
end
return S
