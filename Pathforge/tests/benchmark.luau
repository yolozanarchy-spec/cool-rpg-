-- Synthetic simulation-only workload; excludes Roblox rendering, physics, replication.
local Game=require('../src/ServerScriptService/Services/GameService')
local g=Game.new(1);g.money=100000
local kinds={'Brawler','Sniper','Summoner','Banker','Engineer'}
for i=1,30 do assert(g:action(1,'place',{kind=kinds[(i-1)%5+1],x=5+(i-1)%10*3,z=16+math.floor((i-1)/10)*4})) end
for i=1,200 do g.enemies:spawn(i%4==0 and 'Healer' or 'Tank',50) end
g.phase='Combat'
local timings={};local started=os.clock()
for i=1,200 do local before=os.clock();g:update(.1);timings[i]=(os.clock()-before)*1000 end
table.sort(timings)
print(string.format('Simulation benchmark: 200 steps, start 200 enemies / 30 towers; %.2fms median / %.2fms p95 / %.2fms worst; %.3fs total; %d shared field rebuilds',timings[100],timings[190],timings[200],os.clock()-started,g.nav.rebuilds))
assert(g.health>0 and g.towerCount<=30)
