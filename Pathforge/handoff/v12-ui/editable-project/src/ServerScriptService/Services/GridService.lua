local G=require(if script then script.Parent.Parent.Parent.ReplicatedStorage.Shared.GridUtilities else "../../ReplicatedStorage/Shared/GridUtilities")
local Grid={};Grid.__index=Grid
function Grid.new(config)
 local self=setmetatable({config=config,n=config.GridSize,walls={},towers={},supplies={},terrain={},portalSites={},version=0,spawn={x=1,z=20},goal={x=35,z=20},boundary="North"},Grid)
 return self
end
function Grid:key(x,z) return G.key(x,z,self.n) end
function Grid:blocked(x,z)
 return (self.boundary=="North" and z==1) or (self.boundary=="South" and z==self.n) or (self.boundary=="West" and x==1) or (self.boundary=="East" and x==self.n)
end
function Grid:available(x,z)
 if not G.valid(x,z,self.n) or self:blocked(x,z) then return false end
 local terrain=self.terrain[self:key(x,z)];return terrain==nil or terrain=="Bridge"
end
function Grid:walkable(key,allied)
 local x,z=G.coords(key,self.n);local wall=self.walls[key]
 return self:available(x,z) and (not wall or allied and wall.kind=="Gate")
end
function Grid:alliesReachable(starts)
 local seen=self:flood(true);for _,key in ipairs(starts or {}) do if not seen[key] then return false end end;return true
end
function Grid:flood(allied)
 local goal=self:key(self.goal.x,self.goal.z);if not self:walkable(goal,allied) then return {} end
 local queue={goal};local seen={[goal]=true};local head=1
 while head<=#queue do local k=queue[head];head+=1;for _,v in ipairs(G.neighbors(k,self.n)) do if not seen[v] and self:walkable(v,allied) then seen[v]=true;table.insert(queue,v) end end end
 return seen
end
function Grid:touch() self.version+=1 end
function Grid:reachable(extraStarts)
 local first=self:key(self.spawn.x,self.spawn.z);local goal=self:key(self.goal.x,self.goal.z)
 if not self:available(self.spawn.x,self.spawn.z) or not self:available(self.goal.x,self.goal.z) or self.walls[first] or self.walls[goal] then return false end
 local seen=self:flood(false)
 for _,site in ipairs(self.portalSites) do if not seen[self:key(site.x,site.z)] then return false end end
 if not seen[first] then return false end
 for _,k in ipairs(extraStarts or {}) do if not seen[k] then return false end end
 return true
end
function Grid:isMarker(x,z)
 if (x==self.spawn.x and z==self.spawn.z) or (x==self.goal.x and z==self.goal.z) then return true end
 for _,p in ipairs(self.portalSites) do if p.x==x and p.z==z then return true end end;return false
end
function Grid:entry(x,z)
 if not G.valid(x,z,self.n) then return false end
 local mid=math.floor(self.n/2);local positions={math.floor(self.n/4),mid,math.floor(self.n*3/4)}
 for _,p in ipairs(positions) do if ((x==1 or x==self.n) and z==p) or ((z==1 or z==self.n) and x==p) then return true end end
 return false
end
return Grid
