-- Shared reverse BFS fields: walls/boundary block Royal troops; friendly towers do not.
local G=require(if script then script.Parent.Parent.Parent.ReplicatedStorage.Shared.GridUtilities else "../../ReplicatedStorage/Shared/GridUtilities")
local A={};A.__index=A
function A.new(g) return setmetatable({g=g,fields={},order={},checkedVersion=-1,builds=0,builtThisStep=0},A) end
function A:beginStep()
 self.builtThisStep=0;local grid=self.g.grid
 if self.checkedVersion==grid.version then return end;self.checkedVersion=grid.version
 local keys={};for key in pairs(grid.walls) do table.insert(keys,key) end;table.sort(keys)
 local signature=grid.boundary..":"..grid.spawn.x..":"..grid.spawn.z..":"..table.concat(keys,",")
 if signature~=self.signature then self.fields={};self.order={};self.entry=nil;self.signature=signature end
end
function A:walkable(key)
 local grid=self.g.grid;local x,z=G.coords(key,grid.n);return grid:available(x,z) and not grid.walls[key]
end
function A:field(goal)
 local grid=self.g.grid;local entry=goal==grid:key(grid.spawn.x,grid.spawn.z)
 if entry and self.entry then return self.entry end
 if self.fields[goal] then return self.fields[goal] end
 if self.builtThisStep>=(self.g.config.AllyFieldBudget or 4) or not self:walkable(goal) then return nil end
 self.builtThisStep+=1;self.builds+=1
 local queue={goal};local seen={[goal]=true};local toward={};local head=1;local n=self.g.grid.n
 while head<=#queue do local at=queue[head];head+=1
  for _,key in ipairs(G.neighbors(at,n)) do if not seen[key] and self:walkable(key) then seen[key]=true;toward[key]=at;table.insert(queue,key) end end
 end
 if entry then self.entry=toward;return toward end
 if #self.order>=16 then self.fields[table.remove(self.order,1)]=nil end
 table.insert(self.order,goal);self.fields[goal]=toward;return toward
end
function A:nextKey(from,goal) local field=self:field(goal);return field and field[from] end
return A
