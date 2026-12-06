-- Funded illustrative layout; never the player's default save.
local Game=require('../src/ServerScriptService/Services/GameService')
local W=require('../src/ReplicatedStorage/Shared/WallVisuals')
local g=Game.new(7,{StartMoney=10000})
local function wall(x,z) assert(g:action(7,'place',{kind='Wall',x=x,z=z})) end
for z=8,27 do if z~=23 then wall(10,z) end end
for z=14,34 do if z~=18 then wall(20,z) end end
for z=5,25 do if z~=16 then wall(30,z) end end
for _,t in ipairs({{'Brawler',12,22},{'Sniper',10,20},{'Summoner',20,20},{'Banker',25,32},{'Engineer',23,23}}) do assert(g:action(7,'place',{kind=t[1],x=t[2],z=t[3]})) end
local s=g:snapshot();assert(g.grid:reachable());local walls,towers={},{}
for _,w in pairs(g.grid.walls) do table.insert(walls,string.format('{"x":%d,"z":%d,"mask":%d,"mounted":%s}',w.x,w.z,W.mask(g.grid,w.x,w.z),tostring(g.grid.towers[g.grid:key(w.x,w.z)]~=nil))) end
for _,t in ipairs(s.towers) do table.insert(towers,string.format('{"kind":"%s","x":%d,"z":%d,"mounted":%s}',t.kind,t.x,t.z,tostring(t.wall))) end
print('{"description":"Server-validated funded illustration; not a default save or Studio screenshot","walls":['..table.concat(walls,',')..'],"towers":['..table.concat(towers,',')..'],"path":['..table.concat(s.path,',')..']}')
