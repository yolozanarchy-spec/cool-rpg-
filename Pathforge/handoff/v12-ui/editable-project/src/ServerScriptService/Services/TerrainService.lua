-- Generate a logical map before any Roblox parts or players enter the arena.
local T={}
function T.random(seed)
 local state=math.floor(math.abs(seed or 1))%2147483647;if state==0 then state=1 end
 return function(lo,hi) state=(state*48271)%2147483647;return lo+state%(hi-lo+1) end
end
function T.sites(grid)
 local n=grid.n;local list={};local a,b=math.max(5,math.floor(n*.2)),math.min(n-4,math.floor(n*.8))
 for _,p in ipairs({{a,a},{a,b},{b,a},{b,b},{a+4,a},{a,math.floor(n*.5)},{b,math.floor(n*.5)}}) do
  local x,z=p[1],p[2]
  if grid:available(x,z) and math.abs(x-grid.goal.x)+math.abs(z-grid.goal.z)>=12 and math.abs(x-grid.spawn.x)+math.abs(z-grid.spawn.z)>=6 then table.insert(list,{x=x,z=z,state="Dormant"}) end
 end
 return list
end
function T.generate(grid,seed,layout)
 local random=T.random(seed);grid.terrain={};grid.terrainObjects={};grid.portalSites=T.sites(grid)
 local kinds={"Trees","Ruins","River"};local kind=layout or kinds[random(1,#kinds)];grid.terrainKind=kind;grid.seed=seed
 if kind=="River" then
  local mid=math.floor(grid.n/2);local bridges={math.floor(grid.n*.3),math.floor(grid.n*.7)}
  for x=mid,mid+1 do for z=2,grid.n do
   local bridge=false;for _,b in ipairs(bridges) do if z==b or z==b+1 then bridge=true end end
   grid.terrain[grid:key(x,z)]=bridge and "Bridge" or "Water"
  end end
 else
  local target=random(3,4);local attempts=0
  while #grid.terrainObjects<target and attempts<32 do
   attempts+=1;local x,z=random(5,grid.n-4),random(5,grid.n-4);local name=kind=="Ruins" and (#grid.terrainObjects%2==0 and "House" or "Rock") or (#grid.terrainObjects%3==0 and "Rock" or "Tree")
   local width=name=="House" and 2 or 1;local safe=true;local added={}
   for _,p in ipairs({grid.spawn,grid.goal,table.unpack(grid.portalSites)}) do if math.abs(x-p.x)+math.abs(z-p.z)<5 then safe=false end end
   for dx=0,width-1 do for dz=0,width-1 do local k=grid:key(x+dx,z+dz);if grid.terrain[k] then safe=false end;table.insert(added,k) end end
   if safe then
    for _,k in ipairs(added) do grid.terrain[k]=name end
    if grid:reachable() then table.insert(grid.terrainObjects,{kind=name,x=x,z=z,width=width}) else for _,k in ipairs(added) do grid.terrain[k]=nil end end
   end
  end
 end
 -- A river may intersect an anchor on a small/custom grid; use a safe flat fallback.
 if not grid:reachable() then grid.terrain={};grid.terrainObjects={};grid.terrainKind="Safe field" end
 grid:touch();return grid.terrainKind
end
return T
