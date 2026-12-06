-- Client prediction. The server repeats ownership, collision, budget and connectivity checks.
local G=require(if script then script.Parent.GridUtilities else "./GridUtilities")
local D=require(if script then script.Parent.BuildingDefinitions else "./BuildingDefinitions")
local P={}
function P.validate(state,kind,x,z,config,defs)
 if not state then return false,"Waiting for server" end
 if state.buildMode~=true then return false,"Enter Build Mode first" end
 if state.phase~="Preparation" and not (state.phase=="Combat" and config.BuildDuringWaves) then return false,"Building is unavailable" end
 if not G.valid(x,z,config.GridSize) then return false,"Outside the grid" end
 local n=config.GridSize;local key=G.key(x,z,n);local walls={};local terrain={};local supplies={}
 for _,w in ipairs(state.walls) do walls[G.key(w.x,w.z,n)]=w.kind or "Wall" end
 for _,t in ipairs(state.terrain or {}) do if t.kind~="Bridge" then terrain[G.key(t.x,t.z,n)]=true end end
 for _,s in ipairs(state.supplies or {}) do supplies[G.key(s.x,s.z,n)]=s end
 local function blocked(a,b) return terrain[G.key(a,b,n)] or (state.boundary=="North" and b==1) or (state.boundary=="South" and b==n) or (state.boundary=="West" and a==1) or (state.boundary=="East" and a==n) end
 if blocked(x,z) then return false,"Terrain or boundary blocks this cell" end
 local permanent=kind=="Wall" or kind=="Gate"
 for _,e in ipairs(state.enemyMarkers or {}) do
  if math.abs(e.x-x)<.75 and math.abs(e.z-z)<.75 then return false,"An enemy occupies this cell" end
  if permanent and e.nextKey==key then return false,"An enemy is entering this cell" end
 end
 for _,a in ipairs(state.allyMarkers or {}) do
  if math.abs(a.x-x)<.75 and math.abs(a.z-z)<.75 then return false,"An allied troop occupies this cell" end
  if permanent and a.nextKey==key then return false,"An allied troop is entering this cell" end
 end
 for _,t in ipairs(state.towers) do if t.x==x and t.z==z then return false,"Cell occupied" end end
 if supplies[key] then return false,"A supply occupies this cell" end
 local marker=kind=="Spawn" or kind=="Goal"
 if marker then
  if state.locked or walls[key] then return false,"Layout locked or occupied" end
  if kind=="Spawn" then local valid=false;for _,v in ipairs({math.floor(n/4),math.floor(n/2),math.floor(n*3/4)}) do if ((x==1 or x==n) and z==v) or ((z==1 or z==n) and x==v) then valid=true end end;if not valid then return false,"Choose an edge entry" end end
  if kind=="Goal" then for _,site in ipairs(state.portalSites or {}) do if math.abs(x-site.x)+math.abs(z-site.z)<config.MinSeparation then return false,"Keep the Core away from future portals" end end end
  local other=kind=="Spawn" and state.goal or state.spawn
  if math.abs(x-other.x)+math.abs(z-other.z)<config.MinSeparation then return false,"Move farther from the other marker" end
 else
  for _,p in ipairs({state.spawn,state.goal,table.unpack(state.portalSites or {})}) do if x==p.x and z==p.z then return false,"Keep portal and Core sites clear" end end
  local d=D.Types[kind];local cost=d and d.Cost or defs[kind] and defs[kind].Cost
  if kind=="Wall" then cost=(state.freeWallsRemaining or 0)>0 and 0 or config.WallCost end
  if not cost then return false,"Unknown structure" end
  if state.money<cost then return false,"Not enough money" end
  if permanent and walls[key] then return false,"Cell occupied" end
  if not permanent and walls[key] and (d or walls[key]=="Gate") then return false,"Cannot use this supporting wall" end
  if permanent and #state.walls>=config.MaxWalls then return false,"Wall limit reached" end
  if d and kind~="Wall" then local count=0;for _,s in ipairs(kind=="Gate" and state.walls or state.supplies or {}) do if s.kind==kind then count+=1 end end;if count>=d.Limit then return false,"Supply limit reached" end end
  if not d and #state.towers>=config.MaxTowers then return false,"Tower limit reached" end
 end
 if permanent or marker then
  if permanent then walls[key]=kind end
  local spawn=kind=="Spawn" and {x=x,z=z} or state.spawn;local goal=kind=="Goal" and {x=x,z=z} or state.goal
  local function flood(allied)
   local first=G.key(goal.x,goal.z,n);local q={first};local seen={[first]=true};local head=1
   while head<=#q do local at=q[head];head+=1;for _,v in ipairs(G.neighbors(at,n)) do local a,b=G.coords(v,n)
    if not seen[v] and not blocked(a,b) and (not walls[v] or allied and walls[v]=="Gate") then seen[v]=true;table.insert(q,v) end
   end end;return seen
  end
  local seen=flood(false)
  for _,p in ipairs({spawn,table.unpack(state.portalSites or {})}) do if not seen[G.key(p.x,p.z,n)] then return false,"Keep all portal routes connected" end end
  for _,e in ipairs(state.enemyMarkers or {}) do if not seen[G.key(math.floor(e.x+.5),math.floor(e.z+.5),n)] then return false,"Do not trap an enemy" end end
  local friendly=flood(true);for _,a in ipairs(state.allyMarkers or {}) do if not friendly[G.key(math.floor(a.x+.5),math.floor(a.z+.5),n)] then return false,"Do not trap an allied troop" end end
 end
 return true,walls[key]=="Wall" and not permanent and "Protected mount · half range" or "Valid placement"
end
return P
