local Game=require('../src/ServerScriptService/Services/GameService')
local GridUtils=require('../src/ReplicatedStorage/Shared/GridUtilities')
local passed=0
local function test(name,fn) local ok,err=pcall(fn);if not ok then error('FAIL '..name..': '..tostring(err),0) end;passed+=1;print('PASS',name) end
local function fresh() return Game.new(7) end
local function place(g,kind,x,z) local ok,msg=g:action(7,'place',{kind=kind,x=x,z=z});assert(ok,msg);return g.grid.towers[g.grid:key(x,z)] end

test('Preparation is idle and unauthorized economy requests fail',function()
 local g=fresh();place(g,'Banker',10,10);local money=g.money;g:update(1000);assert(g.money==money);assert(g.phase=='Preparation' and g.wave==0)
 assert(not g:action(9,'place',{kind='Sniper',x=3,z=3}));assert(not g:action(7,'money',{amount=999999}));assert(g.money==money)
 assert(not g:action(7,'place',{kind='Wall',x=0/0,z=2}));assert(not g:action(7,'place',{kind='Wall',x='x',z=2}))
end)
test('Spawn, core, boundary validation and post-start locking',function()
 local g=fresh();assert(g:action(7,'spawn',{x=40,z=10}));assert(g:action(7,'goal',{x=6,z=30}))
 assert(not g:action(7,'boundary',{side='East'}));assert(not g:action(7,'spawn',{x=4,z=4}));assert(g:action(7,'boundary',{side='South'}))
 assert(g:action(7,'start',{}));assert(not g:action(7,'goal',{x=4,z=10}))
end)
test('Walls cannot seal the spawn; overlapping, occupied markers, overspending rejected',function()
 local g=fresh();assert(not g:action(7,'place',{kind='Wall',x=1,z=20}));place(g,'Wall',1,19);place(g,'Wall',1,21)
 assert(not g:action(7,'place',{kind='Wall',x=2,z=20}));assert(not g:action(7,'place',{kind='Wall',x=1,z=19}))
 g.money=0;assert(not g:action(7,'place',{kind='Brawler',x=4,z=4}));assert(g.money==0)
end)
test('Wall mount halves upgraded range; siege drop preserves tower',function()
 local g=fresh();place(g,'Wall',8,8);local t=place(g,'Sniper',8,8);t.points=2
 assert(g:action(7,'upgrade',{x=8,z=8,stat='Range'}));assert(t.stats.Range==44);assert(g.grid.walls[g.grid:key(8,8)].supportedTowerID==t.id)
 assert(g.combat.tower(g,t,1000)==0);local k=g.grid:key(8,8)
 assert(not g.building:damageWall(k,10000,false));assert(g.building:damageWall(k,10000,true));assert(not t.wall and t.stats.Range==88);assert(g.grid.towers[k]==t)
end)
test('50 percent rule chooses peaceful around expensive tower, combat through cheap tower',function()
 local g=fresh();g.grid.spawn={x=2,z=20};g.grid.goal={x=10,z=20};local t=place(g,'Brawler',6,20)
 local p=table.clone(g.enemyDefs.Walker);p.Name='Walker';local start=g.grid:key(2,20)
 local path,mode,a,b=g.nav:route(start,p);assert(mode=='Peaceful' and a<=b*.5);assert(not table.find(path,g.grid:key(6,20)))
 t.hp=1;g.grid:touch();path,mode,a,b=g.nav:route(start,p);assert(mode=='Combat' and a>b*.5);assert(table.find(path,g.grid:key(6,20)))
end)
test('Shared fields cached; structural changes invalidate navigation',function()
 local g=fresh();local p=table.clone(g.enemyDefs.Walker);p.Name='Walker'
 for i=1,100 do assert(g.nav:route(g.grid:key(1,20),p)) end;assert(g.nav.rebuilds==2)
 place(g,'Wall',3,20);g.nav:route(g.grid:key(1,20),p);assert(g.nav.rebuilds==4)
end)
test('All five towers contribute and independently earn XP',function()
 local g=fresh();g.money=10000
 local b=place(g,'Brawler',6,20);local s=place(g,'Sniper',6,23);local sum=place(g,'Summoner',7,20)
 local bank=place(g,'Banker',8,20);local engineer=place(g,'Engineer',7,22);b.hp=400
 g.enemies:spawn('Tank',10);local enemy;for _,e in pairs(g.enemies.units) do enemy=e end;enemy.x=6;enemy.z=21
 g.phase='Combat';g.spatial:rebuild(g.enemies.units)
 for _=1,20 do g.time+=.1;g.towers:update(.1);g.summons:update(.1) end
 assert(b.xp>0 and s.xp>0 and sum.xp>0 and bank.xp>0 and engineer.xp>0);assert(b.hp>400)
 assert(g.summons:count(sum.id)>0 and enemy.hp<enemy.maxHP)
 g.phase='Preparation';local b2=place(g,'Brawler',12,12);b.points=1;assert(g:action(7,'upgrade',{x=6,z=20,stat='Damage'}));assert(b.stats.Damage==16.5 and b2.stats.Damage==15)
end)
test('Ground tower obstruction is attacked and destroyed',function()
 local g=fresh();g.grid.spawn={x=2,z=20};g.grid.goal={x=8,z=20};local t=place(g,'Banker',3,20);t.hp=1;g.grid:touch()
 g.enemies:spawn('Berserker');g.spatial:rebuild(g.enemies.units);g.enemies:update(.1)
 assert(g.grid.towers[g.grid:key(3,20)]==nil)
end)
test('Wall avoidance, healing, friendly retaliation and mounted immunity',function()
 local g=fresh();place(g,'Wall',4,20);place(g,'Brawler',4,20)
 g.enemies:spawn('Healer');g.enemies:spawn('Walker');local healer,walker
 for _,e in pairs(g.enemies.units) do if e.kind=='Healer' then healer=e else walker=e end end
 walker.hp=10;healer.x=3;walker.x=3;g.spatial:rebuild(g.enemies.units);g.enemies:update(.1);assert(walker.hp>10)
 for _=1,40 do g.spatial:rebuild(g.enemies.units);g.enemies:update(.1) end
 assert(g.grid.towers[g.grid:key(4,20)].hp==500)
end)
test('Sell clears summon data and manual repair charges correctly',function()
 local g=fresh();local t=place(g,'Summoner',8,8);g.summons:spawn(t);assert(g.summons:count(t.id)==1)
 t.hp=100;local before=g.money;assert(g:action(7,'repair',{x=8,z=8}));assert(g.money==before-10 and t.hp==150)
 assert(g:action(7,'sell',{x=8,z=8}));assert(g.towerCount==0 and g.summons:count(t.id)==0)
end)
test('Victory, defeat, wave rewards, queued spawns and clean restart',function()
 local g=fresh();g.waves={{{'Walker',1}}};assert(g:action(7,'start',{}));g:update(.1);assert(g.enemies:count()==1)
 for _,e in pairs(g.enemies.units) do g.combat.enemy(g,e,1000) end;g:update(.1);assert(g.phase=='Victory' and g.money>2000)
 assert(g:action(7,'restart',{}));assert(g.phase=='Preparation' and g.wave==0 and g.money==2000 and g.enemies:count()==0)
 g.health=1;g.waves={{{'Tank',1}}};g.grid.goal={x=2,z=20};g:action(7,'start',{})
 for _=1,50 do g:update(.1) end;assert(g.phase=='Defeat')
end)
test('All 20 configured waves continue after one start with no intervening preparation',function()
 local g=fresh();assert(#g.waves==20);assert(g:action(7,'start',{}))
 for _=1,40000 do
  g:update(.1)
  for _,e in pairs(g.enemies.units) do g.combat.enemy(g,e,e.hp) end
  if g.phase=='Victory' then break end
  assert(g.phase=='Combat' and g.health==100)
 end
 assert(g.phase=='Victory' and g.wave==20 and g.completedWaves==20)
end)
test('Client prediction agrees with authoritative placement on sealing, mounts, and budgets',function()
 local Rules=require('../src/ReplicatedStorage/Shared/PlacementRules')
 local g=fresh();place(g,'Wall',1,19);place(g,'Wall',1,21)
 local snap=g:snapshot();assert(not Rules.validate(snap,'Wall',2,20,g.config,g.towerDefs))
 assert(Rules.validate(snap,'Sniper',1,19,g.config,g.towerDefs));assert(not Rules.validate(snap,'Wall',1,20,g.config,g.towerDefs))
 snap.money=0;assert(not Rules.validate(snap,'Brawler',8,8,g.config,g.towerDefs))
end)
test('No peaceful route still permits fighting through ground towers',function()
 local g=fresh();g.money=100000
 -- A wall barrier with one destructible-tower gap.
 for z=2,40 do if z~=20 then place(g,'Wall',5,z) end end
 local t=place(g,'Banker',5,20);local p=table.clone(g.enemyDefs.Walker);p.Name='Walker'
 local path,mode,a,b=g.nav:route(g.grid:key(1,20),p)
 assert(path and mode=='Combat' and a==math.huge and b<math.huge);assert(table.find(path,g.grid:key(5,20)))
end)
test('Summon retaliation and immunity of wall tower to a nearby berserker',function()
 local g=fresh();g.money=5000;local summoner=place(g,'Summoner',4,20);g.summons:spawn(summoner)
 local friend;for _,s in pairs(g.summons.units) do friend=s end
 g.enemies:spawn('Walker');local enemy;for _,e in pairs(g.enemies.units) do enemy=e end
 enemy.x=4;enemy.z=20;g.spatial:rebuild(g.enemies.units);g.enemies:update(.1);assert(friend.hp<friend.maxHP)
 place(g,'Wall',8,20);local tower=place(g,'Banker',8,20)
 g.enemies:spawn('Berserker');for _,e in pairs(g.enemies.units) do if e.kind=='Berserker' then e.x=8;e.z=21 end end
 for _=1,20 do g.spatial:rebuild(g.enemies.units);g.enemies:update(.1) end
 assert(tower.hp==100)
end)
test('Actual enemy movement follows wall detour and damages the core',function()
 local g=fresh();place(g,'Wall',2,20);g.grid.goal={x=5,z=20};g.enemies:spawn('Walker')
 for _=1,200 do
  g.spatial:rebuild(g.enemies.units);g.enemies:update(.1)
  for _,e in pairs(g.enemies.units) do assert(not (math.abs(e.x-2)<.1 and math.abs(e.z-20)<.1)) end
 end
 assert(g.leaks==1 and g.health==95 and g.enemies:count()==0)
end)
print('RESULT',passed,'tests passed')
