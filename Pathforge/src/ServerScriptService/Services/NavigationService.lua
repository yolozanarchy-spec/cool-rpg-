local G=require(if script then script.Parent.Parent.Parent.ReplicatedStorage.Shared.GridUtilities else "../../ReplicatedStorage/Shared/GridUtilities")
local Nav={};Nav.__index=Nav
local function push(h,k,d)
 local i=#h+1;h[i]={k=k,d=d}
 while i>1 do local p=math.floor(i/2);if h[p].d<=d then break end;h[i]=h[p];i=p;h[i]={k=k,d=d} end
end
local function pop(h)
 local top=h[1];local last=table.remove(h);if #h==0 then return top end
 local i=1;h[1]=last
 while true do local a=i*2;if a>#h then break end;local b=a+1;if b<=#h and h[b].d<h[a].d then a=b end
  if h[i].d<=h[a].d then break end;h[i],h[a]=h[a],h[i];i=a
 end
 return top
end
function Nav.new(grid,config) return setmetatable({grid=grid,config=config,cache={},revision=-1,rebuilds=0,lastMS=0},Nav) end
function Nav:cost(k,profile,combat)
 local g=self.grid;local x,z=G.coords(k,g.n)
 if not g:available(x,z) or g.walls[k] then return math.huge end
 local t=g.towers[k]
 if t then
  if not combat then return math.huge end
  return self.config.CellSize/profile.Speed+t.hp/(math.max(1,profile.Damage-(t.stats.Armour or 0))*profile.AttackSpeed)
 end
 return self.config.CellSize/profile.Speed
end
function Nav:field(profile,combat)
 local g=self.grid;if self.revision~=g.version then self.cache={};self.revision=g.version end
 local key=profile.Name..(combat and ":combat" or ":peace")
 if self.cache[key] then return self.cache[key] end
 local startTime=os.clock();local goal=g:key(g.goal.x,g.goal.z);local dist={[goal]=0};local heap={};push(heap,goal,0)
 while #heap>0 do
  local q=pop(heap)
  if q.d==dist[q.k] then
   local cost=self:cost(q.k,profile,combat)
   -- Combat candidate is the shortest physical corridor; price its fights after tracing.
   if combat and cost<math.huge then cost=self.config.CellSize/profile.Speed end
   if cost<math.huge then for _,v in ipairs(G.neighbors(q.k,g.n)) do
    local x,z=G.coords(v,g.n)
    if g:available(x,z) and not g.walls[v] then
     local d=q.d+cost;if d<(dist[v] or math.huge) then dist[v]=d;push(heap,v,d) end
    end
   end end
  end
 end
 self.rebuilds+=1;self.lastMS=(os.clock()-startTime)*1000;self.cache[key]=dist;return dist
end
function Nav:trace(start,profile,combat)
 local field=self:field(profile,combat)
 if not field[start] then return nil,math.huge end
 local path={start};local at=start;local total=0;local goal=self.grid:key(self.grid.goal.x,self.grid.goal.z);local seen={[start]=true}
 for _=1,self.grid.n*self.grid.n do
  if at==goal then return path,total end
  local best=nil;local score=math.huge
  for _,v in ipairs(G.neighbors(at,self.grid.n)) do
   local actual=self:cost(v,profile,combat)
   local cost=if combat and actual<math.huge then self.config.CellSize/profile.Speed else actual
   cost+=(field[v] or math.huge)
   if not seen[v] and cost<score then best=v;score=cost end
  end
  if not best then return nil,math.huge end
  total+=self:cost(best,profile,combat);at=best;seen[at]=true;table.insert(path,at)
 end
 return nil,math.huge
end
function Nav:route(start,profile)
 local peaceful,a=self:trace(start,profile,false);local combat,b=self:trace(start,profile,true)
 if peaceful and (not combat or a<=b*self.config.PeacefulThreshold) then return peaceful,"Peaceful",a,b end
 return combat,"Combat",a,b
end
return Nav
