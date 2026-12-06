local Game=require('../src/ServerScriptService/Services/GameService')
local Collection=require('../src/ServerScriptService/Services/CollectionService')
local Lobby=require('../src/ServerScriptService/Services/LobbyService')
local Siege=require('../src/ServerScriptService/Services/SiegeService')
local passed=0
local function test(name,fn) local ok,why=pcall(fn);if not ok then error('FAIL '..name..': '..tostring(why),0) end;passed+=1;print('PASS',name) end
local function fresh(overrides)
 local g=Game.new(7,overrides);g.waves={{{'Tank',1,100}},{{'Tank',1,100}},{{'Tank',1,100}}};return g
end
local function kill(g,wave)
 for _,e in pairs(g.enemies.units) do if not wave or e.waveID==wave then g.combat.enemy(g,e,e.hp) end end
end

test('One manual start continues directly into later waves without a preparation phase',function()
 local g=fresh();assert(not g.autoSkip);g:update(30);assert(g.wave==0 and g.phase=='Preparation')
 assert(g:action(7,'start',{}))
 for wave=1,3 do
  g:update(.1);kill(g,wave);g:update(.1)
  if wave<3 then assert(g.phase=='Combat' and g.wave==wave+1) else assert(g.phase=='Victory') end
  assert(g.completedWaves==wave)
 end
end)
test('Auto Skip waits for spawning plus three game seconds, keeps survivors and awards nothing for sending',function()
 local g=fresh();g:action(7,'autoSkip',{active=true});g:action(7,'start',{});g:update(.1)
 local first=g.enemies.units[g.serial];local money=g.money;g:update(2.9);assert(g.wave==1)
 g:update(.2);assert(g.wave==2 and first.hp>0 and g.money==money and g.completedWaves==0)
 g:update(.1);assert(g.enemies:count()==2)
 local s=g:snapshot();assert(#s.activeWaves==2 and s.activeWaves[1].number==1 and s.activeWaves[2].number==2 and s.remaining==2)
 assert(s.autoStart==nil and s.autoRemaining==nil)
end)
test('Manual send overlaps enemies but cannot discard pending spawns or exceed the final wave',function()
 local g=fresh();g.waves={{{'Tank',2,100}},{{'Walker',1}}};g:action(7,'start',{})
 assert(not g:action(7,'start',{}));g:update(.1);assert(not g:action(7,'start',{}))
 g:update(1.1);local ids={};for id in pairs(g.enemies.units) do table.insert(ids,id) end;assert(#ids==2)
 local money=g.money;assert(g:action(7,'start',{}));assert(g.completedWaves==0 and g.money==money)
 for _,id in ipairs(ids) do assert(g.enemies.units[id] and g.enemies.units[id].hp>0) end
 g:update(.1);assert(not g:action(7,'start',{}) and g.wave==2 and g.enemies:count()==3)
end)
test('Out-of-order clears pay the original wave once; final victory waits for all older survivors',function()
 local g=fresh({AutoSkipDelay=.1});g:action(7,'autoSkip',{active=true});g:action(7,'start',{});g:update(1)
 assert(g.wave==3 and g.enemies:count()==3)
 local money=g.money;local bounty=0
 for _,e in pairs(g.enemies.units) do if e.waveID>1 then bounty+=e.reward end end
 kill(g,2);kill(g,3);g:update(.1)
 local rewards=(g.config.WaveReward+2*15)+(g.config.WaveReward+3*15)
 assert(g.money==money+bounty+rewards and g.completedWaves==2 and g.phase=='Combat' and g.enemies:count()==1)
 local paid=g.money;g:update(1);assert(g.money==paid and g.completedWaves==2)
 kill(g,1);g:update(.1);assert(g.phase=='Victory' and g.completedWaves==3 and not g.autoSkip and not g.waveService.nextWaveAt)
end)
test('Disabling Auto Skip cancels its countdown without deleting enemies or stopping normal continuation',function()
 local g=fresh();g:action(7,'autoSkip',{active=true});g:action(7,'start',{});g:update(.1);assert(g:snapshot().nextWaveIn)
 g:update(1);g:action(7,'autoSkip',{active=false});g:update(4)
 assert(g.wave==1 and g.enemies:count()==1 and not g:snapshot().nextWaveIn)
 kill(g,1);g:update(.1);assert(g.phase=='Combat' and g.wave==2)
end)
test('Enemy limits backpressure pending waves; no queued enemies are dropped or rewarded early',function()
 local g=fresh({MaxEnemies=1,AutoSkipDelay=.1,SpawnInterval=.1});g.waves={{{'Tank',2,100}},{{'Tank',1,100}}}
 g:action(7,'autoSkip',{active=true});g:action(7,'start',{});g:update(1)
 assert(g.wave==1 and g.enemies:count()==1 and g.waveService.records[1].pending==1 and g.completedWaves==0)
 kill(g,1);g:update(.1);assert(g.enemies:count()==1 and g.waveService.records[1].pending==0)
 g:update(.2);assert(g.wave==2 and g.waveService.records[2].pending==1 and g.completedWaves==0)
 kill(g,1);g:update(.1);assert(g.completedWaves==1 and g.enemies:count()==1 and g.waveService.records[2].pending==0)
 kill(g,2);g:update(.1);assert(g.phase=='Victory' and g.completedWaves==2)
end)
test('Wave clears preserve sentinels, temporary buffs and active real-time mini-game sessions',function()
 local g=fresh();assert(g:action(7,'place',{kind='Summoner',x=8,z=8}));g:action(7,'start',{});g:update(.1)
 local id,unit=next(g.summons.units);assert(id)
 g.buffs:add({id='Carry',stat='Damage',magnitude=.2,duration=20})
 g:setPlayerPosition(7,g.config.Stations.Mining);assert(g:action(7,'miniStart',{kind='Mining'}));local session=g.minigames.sessions[7]
 kill(g,1);g:update(.1)
 assert(g.phase=='Combat' and g.wave==2 and g.summons.units[id]==unit and g.buffs.active.Carry and g.minigames.sessions[7]==session)
end)
test('Auto Skip uses simulation time at 1x and 5x while station clocks remain real-time',function()
 local normal,fast=fresh(),fresh()
 for _,g in ipairs({normal,fast}) do g:action(7,'autoSkip',{active=true});g:action(7,'start',{}) end
 fast:action(7,'speed',{value=5})
 for _=1,50 do normal:update(.1) end
 for _=1,10 do fast:update(.1) end
 assert(normal.wave==2 and fast.wave==2 and math.abs(normal.time-fast.time)<1e-6)
 assert(math.abs(normal.realTime-fast.realTime*5)<1e-6 and normal.enemies:count()==fast.enemies:count())
end)
test('Auto Skip is owner-validated and boolean-only, unavailable in siege, and old Auto Play intents are rejected',function()
 local g=fresh();assert(not g:action(8,'autoSkip',{active=true}))
 for _,value in ipairs({1,'true',0/0}) do assert(not g:action(7,'autoSkip',{active=value})) end
 assert(not g:action(7,'autoStart',{active=true}));assert(not g.autoSkip)
 g.siege=Siege.new(g,8,{duration=120,buildTime=30});assert(not g:action(7,'autoSkip',{active=true}) and not g.autoSkip)
end)
test('Collection rewards count actual overlapped clears once rather than the latest wave sent',function()
 local c=Collection.new();c.profiles[7]=Collection.fresh();local l=Lobby.new(c);assert(l:queue(7,'Solo'));local g=l.active.game
 g.waves={{{'Tank',1,100}},{{'Tank',1,100}}};g:action(7,'start',{});l:update(.1);g:action(7,'start',{});l:update(.1)
 assert(c.profiles[7].coins==300);kill(g,2);l:update(.1);assert(c.profiles[7].coins==325 and g.completedWaves==1)
 l:update(1);assert(c.profiles[7].coins==325);kill(g,1);l:update(.1);assert(c.profiles[7].coins==350 and g.phase=='Victory')
end)
print('RESULT',passed,'continuous-wave and Auto Skip tests passed')
