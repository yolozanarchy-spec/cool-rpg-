local Game=require('../src/ServerScriptService/Services/GameService')
local Rules=require('../src/ReplicatedStorage/Shared/PlacementRules')
local passed=0
local function test(name,fn) local ok,e=pcall(fn);if not ok then error('FAIL '..name..': '..tostring(e),0) end;passed+=1;print('PASS',name) end
local function fresh() return Game.new(7) end
local function place(g,kind,x,z) local ok,msg=g:action(7,'place',{kind=kind,x=x,z=z});assert(ok,msg);return g.grid.towers[g.grid:key(x,z)] end
local function busy(g)
 g.waves={{{'Tank',1,1000}}};assert(g:action(7,'start',{}));g:update(.1)
end

test('Free wall refunds never generate money and paid walls refund only paid amount',function()
 local g=fresh();local before=g.money
 for _=1,100 do place(g,'Wall',4,4);assert(g.grid.walls[g.grid:key(4,4)].free);assert(g:action(7,'sell',{x=4,z=4}));assert(g.money==before and g.freeWallsRemaining==25) end
 for x=2,26 do place(g,'Wall',x,8) end
 assert(g.freeWallsRemaining==0 and g.money==before)
 place(g,'Wall',27,8);assert(not g.grid.walls[g.grid:key(27,8)].free and g.money==before-25)
 assert(g:action(7,'sell',{x=27,z=8}));assert(g.money==before-25+17 and g.freeWallsRemaining==0)
 assert(g:action(7,'sell',{x=2,z=8}));assert(g.freeWallsRemaining==1)
 g.money=0;local snapshot=g:snapshot();assert(Rules.validate(snapshot,'Wall',2,9,g.config,g.towerDefs));place(g,'Wall',2,9);assert(g.money==0)
end)
test('Relocation preserves independent progression, upgrades, health and support identity',function()
 local g=fresh();local t=place(g,'Sniper',8,8);t.level=4;t.xp=23;t.points=2;t.nextXP=195;t.hp=40
 assert(g:action(7,'upgrade',{x=8,z=8,stat='Range'}));local before=g.money
 place(g,'Wall',10,10);assert(g:action(7,'relocate',{x=8,z=8,toX=10,toZ=10}))
 assert(g.grid.towers[g.grid:key(10,10)]==t and t.level==4 and t.xp==23 and t.points==1 and t.hp==40 and t.nextXP==195 and t.stats.Range==44 and t.wall)
 assert(g.grid.walls[g.grid:key(10,10)].supportedTowerID==t.id and g.money==before)
 assert(g:action(7,'relocate',{x=10,z=10,toX=12,toZ=12}));assert(not t.wall and t.stats.Range==88 and t.hp==40 and not g.grid.walls[g.grid:key(10,10)].supportedTowerID)
 assert(not g:action(7,'relocate',{x=12,z=12,toX=1,toZ=20}));assert(t.x==12)
 busy(g);assert(not g:action(7,'relocate',{x=12,z=12,toX=13,toZ=13}))
end)
test('Character build range and camera changes preserve match and positions',function()
 local g=fresh();g:setPlayerPosition(7,{x=8,z=8});local pos=g.positions[7]
 assert(g:setCameraMode(7,'Character'));assert(not g:action(7,'place',{kind='Brawler',x=30,z=30}))
 place(g,'Brawler',9,8);assert(g:setCameraMode(7,'Commander'));place(g,'Sniper',30,30)
 assert(g.positions[7]==pos and g.wave==0 and g.health==100);assert(not g:setCameraMode(9,'Character'))
 g:setCameraMode(7,'Character');assert(not g:action(7,'relocate',{x=9,z=8,toX=25,toZ=25}))
end)
test('Paid hold repair is proximity validated, capped, stops on stale input and never grants XP',function()
 local g=fresh();local t=place(g,'Brawler',8,8);t.hp=100;g:setPlayerPosition(7,{x=8,z=10});busy(g)
 local before=g.money;assert(g:action(7,'repairHold',{x=8,z=8,active=true}))
 for _=1,5 do g:update(.1) end
 assert(math.abs(t.hp-102.5)<.001 and math.abs(g.money-(before-1.25))<.001 and t.xp==0)
 assert(g:action(7,'repairHold',{x=8,z=8,active=false}));g:update(.5);assert(t.hp==102.5)
 g:setPlayerPosition(7,{x=30,z=30});assert(not g:action(7,'repairHold',{x=8,z=8,active=true}))
 g:setPlayerPosition(7,{x=8,z=8});assert(g:action(7,'repairHold',{x=8,z=8,active=true}));g:update(1);assert(t.hp==102.5)
 g.money=.1;assert(g:action(7,'repairHold',{x=8,z=8,active=true}));g:update(.1);assert(g.money>=0 and t.hp<=102.7+.001)
end)
test('Rally targets nearby towers, expires, has persistent cooldown and buffs mounted range after upgrades',function()
 local g=fresh();local near=place(g,'Sniper',8,8);local far=place(g,'Brawler',30,30);g:setPlayerPosition(7,{x=8,z=8});busy(g)
 assert(g:action(7,'rally',{}));assert(g:effectiveStats(near).AttackSpeed==.6 and g:effectiveStats(far).AttackSpeed==2)
 assert(not g:action(7,'rally',{}));g:setCameraMode(7,'Character');g:setCameraMode(7,'Commander');assert(g.rallyReadyAt>g.time)
 local remaining=g.rallyReadyAt-g.time;g.time+=8.01;g.buffs:update();assert(g:effectiveStats(near).AttackSpeed==.5 and not g:action(7,'rally',{}))
 assert(g.buffs:add({id='Range',source='Test',target='AllTowers',stat='Range',magnitude=.2,duration=20}))
 g.phase='Preparation';place(g,'Wall',12,12);local mounted=place(g,'Sniper',12,12)
 assert(math.abs(g:effectiveStats(mounted).Range*2-g:effectiveStats(near).Range)<.001)
end)
test('Buffs replace rather than multiply, cap cross-source stacking, shield absorbs and expires',function()
 local g=fresh();local t=place(g,'Brawler',8,8)
 for _=1,20 do assert(g.buffs:add({id='one',stat='Damage',magnitude=.25,duration=20})) end
 assert(g:effectiveStats(t).Damage==18.75)
 g.buffs:add({id='two',stat='Damage',magnitude=10,duration=20});assert(g:effectiveStats(t).Damage==22.5)
 g.buffs:shield(15,30,'Test');g:damageCore(7);assert(g.health==100 and g.buffs.core.remaining==8)
 g:damageCore(10);assert(g.health==98 and not g.buffs.core)
 g.buffs:shield(15,30,'Test');g.time=31;g.buffs:update();g:damageCore(5);assert(g.health==93 and not g.buffs.core)
 assert(not g.buffs:add({id='nan',stat='Damage',magnitude=0/0,duration=20}))
end)
test('Mini-game action integration keeps waves moving and rejects unauthorized score/reward messages',function()
 local g=fresh();busy(g);g:setPlayerPosition(7,g.config.Stations.Mining)
 assert(g:action(7,'miniStart',{kind='Mining'}));local session=g.minigames.sessions[7];local id=session.id
 local initialX;for _,e in pairs(g.enemies.units) do initialX=e.x end
 for _=1,10 do g:update(.1) end
 for _,e in pairs(g.enemies.units) do assert(e.x>initialX) end
 assert(g.minigames.sessions[7]==session);assert(not g:action(8,'miniInput',{sessionID=id,input=session.target}))
 assert(not g:action(7,'reward',{money=9999}));assert(not g:action(7,'miniComplete',{sessionID=id,score=9999}))
 assert(not g:action(7,'miniCancel',{sessionID=id+1}));assert(g:action(7,'miniCancel',{sessionID=id}))
 local ready=g.minigames.cooldowns[7].Mining;g:setCameraMode(7,'Character');g:setPlayerPosition(7,nil);g:setPlayerPosition(7,g.config.Stations.Mining);assert(g.minigames.cooldowns[7].Mining==ready)
end)
test('End of match and restart remove buffs, shields, sessions, holds and wall accounting',function()
 local g=fresh();busy(g);g:setPlayerPosition(7,g.config.Stations.Blacksmith);g:action(7,'miniStart',{kind='Blacksmith'})
 g.buffs:add({id='Temp',stat='Damage',magnitude=.2,duration=20});g.buffs:shield(15,30,'Test');g.health=0;g:update(.1)
 assert(g.phase=='Defeat' and next(g.buffs.active)==nil and not g.buffs.core and not g.minigames.sessions[7])
 assert(g:action(7,'restart',{}));assert(g.freeWallsRemaining==25 and g.money==2000 and g.rallyReadyAt==0 and not g.minigames.cooldowns[7])
end)
test('First target uses remaining route rather than geometric proximity',function()
 local g=fresh();local sniper=place(g,'Sniper',20,20);g.enemies:spawn('Tank');g.enemies:spawn('Tank');local list={}
 for _,e in pairs(g.enemies.units) do table.insert(list,e) end
 list[1].x=22;list[1].z=20;list[1].path={1,2,3,4,5,6,7,8,9,10};list[1].index=2
 list[2].x=18;list[2].z=20;list[2].path={1,2,3};list[2].index=2
 g.spatial:rebuild(g.enemies.units);g.towers:update(.1);assert(list[2].hp==200 and list[1].hp==250)
end)
print('RESULT',passed,'interactive update tests passed')
