-- Four previewed entry candidates; no surprise changes during a running match.
local E={}
function E.candidates(grid,minimum)
 local n=grid.n;local a,b=math.floor(n/4),math.floor(n*3/4)
 local source=(grid.boundary=="North" or grid.boundary=="South") and {{x=1,z=a},{x=1,z=b},{x=n,z=a},{x=n,z=b}} or {{x=a,z=1},{x=b,z=1},{x=a,z=n},{x=b,z=n}}
 local out={};local previous=grid.spawn
 for _,p in ipairs(source) do
  if grid:available(p.x,p.z) and not grid.walls[grid:key(p.x,p.z)] and not grid.towers[grid:key(p.x,p.z)] and math.abs(grid.goal.x-p.x)+math.abs(grid.goal.z-p.z)>=(minimum or 12) then
   grid.spawn=p;if grid:reachable() then table.insert(out,p) end
  end
 end
 grid.spawn=previous;return out
end
return E
