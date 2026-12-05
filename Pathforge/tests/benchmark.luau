-- Synthetic simulation-only workload. No Roblox renderer, character physics, UI or replication.
-- Each scenario uses a fresh match, 30 mixed towers and high-HP enemies to retain load.
local Game=require('../src/ServerScriptService/Services/GameService')
local kinds={'Brawler','Sniper','Summoner','Banker','Engineer'}
local steps=200
for _,enemyCount in ipairs({50,100,200}) do
 math.randomseed(2718+enemyCount)
 local g=Game.new(1);g.money=100000
 if g.setPlayerPosition then g:setPlayerPosition(1,{x=20,z=20}) end
 for i=1,30 do
  local ok,why=g:action(1,'place',{kind=kinds[(i-1)%5+1],x=5+(i-1)%10*3,z=16+math.floor((i-1)/10)*4,cameraMode='Commander'})
  assert(ok,why)
 end
 for i=1,enemyCount do g.enemies:spawn(i%4==0 and 'Healer' or 'Tank',50) end
 g.phase='Combat'
 local timings={};local peakEnemies=g.enemies:count();local started=os.clock()
 for i=1,steps do
  local before=os.clock();g:update(.1);timings[i]=(os.clock()-before)*1000
  peakEnemies=math.max(peakEnemies,g.enemies:count())
 end
 local total=os.clock()-started;table.sort(timings)
 print(string.format('Simulation-only benchmark: %d steps / %.1fs simulated, start %d enemies / 30 towers; %.2fms median / %.2fms p95 / %.2fms worst; %.3fs wall time; %d shared field rebuilds; peak %d / remaining %d enemies',steps,steps*.1,enemyCount,timings[math.ceil(steps*.5)],timings[math.ceil(steps*.95)],timings[steps],total,g.nav.rebuilds,peakEnemies,g.enemies:count()))
 assert(g.health>0 and g.towerCount<=30)
end
print('Measurement boundary: excludes Roblox model motion, character physics, rendering, UI and network; these numbers do not establish Studio FPS or multiplayer capacity.')
