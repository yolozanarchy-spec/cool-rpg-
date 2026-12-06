-- Client prediction only. The authoritative server independently validates every request.
local G=require(if script then script.Parent.GridUtilities else "./GridUtilities")
local P={}
function P.validate(state,kind,x,z,config,defs)
 if not state then return false,"Waiting for server" end
 if state.phase~="Preparation" and not (state.phase=="Combat" and config.BuildDuringWaves) then return false,"Building is unavailable" end
 if not G.valid(x,z,config.GridSize) then return false,"Outside the grid" end
 local n=config.GridSize
 for _,e in ipairs(state.enemyMarkers or {}) do
  if math.abs(e.x-x)<.75 and math.abs(e.z-z)<.75 then return false,"An enemy occupies this cell" end
  if kind=="Wall" and e.nextKey==G.key(x,z,n) then return false,"An enemy is entering this cell" end
 end
 for _,ally in ipairs(state.allyMarkers or {}) do
  if math.abs(ally.x-x)<.75 and math.abs(ally.z-z)<.75 then return false,"An allied troop occupies this cell" end
  if kind=="Wall" and ally.nextKey==G.key(x,z,n) then return false,"An allied troop is entering this cell" end
 end
 local function blocked(a,b) return (state.boundary=="North" and b==1) or (state.boundary=="South" and b==n) or (state.boundary=="West" and a==1) or (state.boundary=="East" and a==n) end
 if blocked(x,z) then return false,"Boundary is blocked" end
 local wallAt=false
 for _,t in ipairs(state.towers) do if t.x==x and t.z==z then return false,"Cell occupied" end end
 local walls={};for _,w in ipairs(state.walls) do walls[G.key(w.x,w.z,n)]=true;if w.x==x and w.z==z then wallAt=true end end
 if kind=="Spawn" or kind=="Goal" then
  if state.locked then return false,"Layout is locked" end
  if wallAt then return false,"Cell occupied" end
  if kind=="Spawn" then
   local valid=false
   for _,v in ipairs({math.floor(n/4),math.floor(n/2),math.floor(n*3/4)}) do if ((x==1 or x==n) and z==v) or ((z==1 or z==n) and x==v) then valid=true end end
   if not valid then return false,"Choose an orange edge pad" end
  end
  local other=if kind=="Spawn" then state.goal else state.spawn
  if math.abs(x-other.x)+math.abs(z-other.z)<config.MinSeparation then return false,"Move farther from the other marker" end
 else
  if (state.spawn.x==x and state.spawn.z==z) or (state.goal.x==x and state.goal.z==z) then return false,"Keep markers clear" end
  local cost=kind=="Wall" and ((state.freeWallsRemaining or 0)>0 and 0 or config.WallCost) or (defs[kind] and defs[kind].Cost)
  if not cost then return false,"Unknown structure" end
  if state.money<cost then return false,"Not enough money" end
  if kind=="Wall" and wallAt then return false,"Wall already exists" end
  if kind=="Wall" and #state.walls>=config.MaxWalls then return false,"Wall limit reached" end
  if kind~="Wall" and #state.towers>=config.MaxTowers then return false,"Tower limit reached" end
 end
 -- Flood-fill only when adding permanent walls or moving markers.
 if kind=="Wall" or kind=="Spawn" or kind=="Goal" then
  if kind=="Wall" then walls[G.key(x,z,n)]=true end
  local spawn=kind=="Spawn" and {x=x,z=z} or state.spawn;local goal=kind=="Goal" and {x=x,z=z} or state.goal
  local first=G.key(spawn.x,spawn.z,n);local target=G.key(goal.x,goal.z,n);local queue={first};local seen={[first]=true};local head=1
  while head<=#queue do
   local k=queue[head];head+=1
   for _,v in ipairs(G.neighbors(k,n)) do local a,b=G.coords(v,n);if not seen[v] and not walls[v] and not blocked(a,b) then seen[v]=true;table.insert(queue,v) end end
  end
  if not seen[target] then return false,"Keep an open route to the core" end
  for _,e in ipairs(state.enemyMarkers or {}) do
   if not seen[G.key(math.floor(e.x+.5),math.floor(e.z+.5),n)] then return false,"Do not trap an active enemy" end
  end
  for _,ally in ipairs(state.allyMarkers or {}) do
   if not seen[G.key(math.floor(ally.x+.5),math.floor(ally.z+.5),n)] then return false,"Do not trap an allied troop" end
  end
  return true,"Valid placement"
 end
 return true,wallAt and "Protected mount · half range" or "Ground placement · full range"
end
return P
