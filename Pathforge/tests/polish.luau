local Game=require('../src/ServerScriptService/Services/GameService')
local M=require('../src/ServerScriptService/Services/MilestoneService')
local P=require('../src/ReplicatedStorage/Shared/PlacementRules')
local passed=0
local function test(name,fn) local ok,e=pcall(fn);if not ok then error('FAIL '..name..': '..tostring(e),0) end;passed+=1;print('PASS',name) end
local function fresh() return Game.new(7) end
local function place(g,kind,x,z) local ok,msg=g:action(7,'place',{kind=kind,x=x,z=z});assert(ok,msg);return g.grid.towers[g.grid:key(x,z)] end
local function grant(g,t,id)
 t.level=math.max(t.level,(t.milestonesClaimed or 0)*10+10);t.perkChoices={id};t.pendingMilestones=1
 local ok,msg=g:action(7,'milestone',{x=t.x,z=t.z,id=id});assert(ok,msg)
end

test('24 unique upgrades, compatible random offers and server-only choice validation',function()
 assert(#M.definitions==24);local seen={};for _,d in ipairs(M.definitions) do assert(not seen[d.id]);seen[d.id]=true end
 for _,kind in ipairs({'Brawler','Sniper','Summoner','Banker','Engineer'}) do
  local g=fresh();g.money=10000;local t=place(g,kind,8,8);t.level=9;M.refresh(t,g.config);assert(#t.perkChoices==0)
  t.level=10;M.refresh(t,g.config);assert(#t.perkChoices==3)
  local options=table.clone(t.perkChoices);M.refresh(t,g.config);assert(table.concat(options)==table.concat(t.perkChoices))
  for _,id in ipairs(options) do for _,d in ipairs(M.definitions) do if d.id==id then assert(not d.kinds or table.find(d.kinds,kind)) end end end
  assert(not g:action(8,'milestone',{x=8,z=8,id=options[1]}));assert(not g:action(7,'milestone',{x=8,z=8,id='forged'}))
  assert(g:action(7,'milestone',{x=8,z=8,id=options[1]}));assert(t.perks[options[1]] and t.milestonesClaimed==1)
  assert(not g:action(7,'milestone',{x=8,z=8,id=options[1]}));t.level=20;M.refresh(t,g.config);assert(#t.perkChoices==3 and not table.find(t.perkChoices,options[1]))
 end
end)
test('Permanent kill damage is credited once and isolated per tower',function()
 local g=fresh();local a=place(g,'Brawler',8,8);local b=place(g,'Brawler',12,12);grant(g,a,'harvest')
 g.enemies:spawn('Walker');local e;for _,enemy in pairs(g.enemies.units) do e=enemy end
 g.combat.enemy(g,e,1000,a);assert(math.abs(a.stats.Damage-15.1)<1e-7 and b.stats.Damage==15)
 g.combat.enemy(g,e,1000,a);assert(math.abs(a.killDamage-.1)<1e-7)
 assert(g:action(7,'relocate',{x=8,z=8,toX=9,toZ=9}));assert(g.grid.towers[g.grid:key(9,9)]==a and a.perks.harvest)
end)
test('Doubled range and raw upgrades retain exact half mounted range',function()
 local g=fresh();g.money=10000;local a=place(g,'Sniper',8,8);place(g,'Wall',12,12);local b=place(g,'Sniper',12,12)
 grant(g,a,'longwatch');grant(g,b,'longwatch');a.points=1;b.points=1
 g:action(7,'upgrade',{x=8,z=8,stat='Range'});g:action(7,'upgrade',{x=12,z=12,stat='Range'})
 assert(a.stats.Range==176 and b.stats.Range==88)
end)
test('Chain, splash, extra strikes, frost and execution affect real attacks',function()
 local g=fresh();local t=place(g,'Sniper',8,8);t.perks={chain=true,splash=true,frost=true,volley=true};t.shots=3
 for i=1,4 do g.enemies:spawn('Tank');local e=g.enemies.units[g.serial];e.x=9+i*.2;e.z=8;e.path={1,2};e.index=2 end
 g.spatial:rebuild(g.enemies.units);g.towers:update(.1)
 local hurt=0;local frozen=0;for _,e in pairs(g.enemies.units) do if e.hp<250 then hurt+=1 end;if e.slowUntil then frozen+=1 end end
 assert(hurt==4 and frozen==1 and t.shots==4)
 t.perks.execute=true;g.enemies:spawn('Tank');local e=g.enemies.units[g.serial];e.hp=50
 local actual=g.combat.enemy(g,e,20,t);assert(actual==30)
end)
test('Every role-specific stat perk is functional and contribution XP stays independent',function()
 local g=fresh();g.money=10000
 local bank=place(g,'Banker',8,8);grant(g,bank,'income');assert(bank.stats.Income==7.5);grant(g,bank,'dividend');assert(bank.stats.WaveBonus==100)
 local sum=place(g,'Summoner',12,12);grant(g,sum,'swarm');assert(sum.stats.SummonLimit==5)
 g.summons:spawn(sum);local unit=g.summons.units[g.serial];unit.hp=30
 grant(g,sum,'elite');assert(sum.stats.SummonDamage==15 and sum.stats.SummonHealth==105 and unit.maxHP==105 and unit.hp==75)
 grant(g,sum,'quickSummon');assert(sum.stats.SummonInterval==3.25 and sum.stats.SummonSpeed==15)
 local eng=place(g,'Engineer',15,12);grant(g,eng,'masterRepair');grant(g,eng,'areaRepair');assert(eng.stats.Repair==17.5 and eng.stats.RepairTargets==3)
 grant(g,eng,'overclock');sum.hp=50;g.towers:update(.1);assert(g.buffs:factor('AttackSpeed',sum.id)==1.15)
 local other=place(g,'Brawler',20,20);grant(g,other,'armor');assert(other.stats.Health==750 and other.stats.Armour==5)
 grant(g,other,'regen');assert(other.stats.Regen==3);grant(g,other,'mentor');local before=other.xp;g.upgrade.xp(other,10,g.config);assert(other.xp-before==15)
end)
test('Credited kills apply actual-damage lifesteal, bounties and summon-owner healing only once',function()
 local g=fresh();g.money=10000;local a=place(g,'Brawler',8,8);grant(g,a,'vampire');grant(g,a,'bounty');a.hp=400
 g.enemies:spawn('Walker');local e=g.enemies.units[g.serial];local before=g.money;local health=e.hp
 g.combat.enemy(g,e,1000,a);assert(a.hp==400+health*.05 and g.money==before+e.reward+2)
 g.combat.enemy(g,e,1000,a);assert(g.money==before+e.reward+2 and g.kills==1)
 local sum=place(g,'Summoner',12,12);grant(g,sum,'soulRepair');sum.hp=40
 g.enemies:spawn('Walker');g.combat.enemy(g,g.enemies.units[g.serial],1000,sum);assert(sum.hp==50)
 sum.upgrades.SummonLimit=9;sum.perks.swarm=true;sum.stats=g.upgrade.stats(sum,g.towerDefs,g.statDefs);sum.points=1
 assert(g:snapshot().towers and g:effectiveStats(sum).SummonLimit==12)
 assert(not g:action(7,'upgrade',{x=12,z=12,stat='SummonLimit'}) and sum.points==1)
end)
test('Banker interest and dividends pay once on wave clear using authoritative money',function()
 local g=fresh();g.money=10000;local bank=place(g,'Banker',8,8)
 grant(g,bank,'income');grant(g,bank,'dividend');grant(g,bank,'interest')
 g.waves={{{'Walker',1}}};assert(g:action(7,'start',{}));g:update(.1)
 for _,e in pairs(g.enemies.units) do g.combat.enemy(g,e,e.hp) end
 g.money=200;g:update(.1)
 local subtotal=200+bank.stats.Income*.1+g.config.WaveReward+15+bank.stats.WaveBonus
 assert(g.phase=='Victory' and math.abs(g.money-(subtotal+math.min(100,math.floor(subtotal*.03))))<1e-6)
 local final=g.money;g:update(1);assert(g.money==final)
end)
test('Active construction preserves routes for every enemy, rejects overlap and spends nothing on rejection',function()
 local g=fresh();for _,p in ipairs({{4,4},{5,4},{6,4},{4,5},{6,5},{4,6},{6,6}}) do place(g,'Wall',p[1],p[2]) end
 g.enemies:spawn('Walker');local e=g.enemies.units[g.serial];e.x=5;e.z=5;g.phase='Combat'
 local before=g.money;local free=g.freeWallsRemaining
 assert(not g:action(7,'place',{kind='Wall',x=5,z=6}));assert(g.money==before and g.freeWallsRemaining==free)
 assert(not g:action(7,'place',{kind='Brawler',x=5,z=5}));place(g,'Brawler',5,6)
 place(g,'Wall',12,12);assert(P.validate(g:snapshot(),'Wall',13,12,g.config,g.towerDefs))
 e.path={g.grid:key(5,5),g.grid:key(5,4)};e.index=2
 assert(not g:action(7,'place',{kind='Wall',x=5,z=4}))
end)
test('Auto Skip preserves first-wave preparation, overlaps survivors and resets on restart',function()
 local g=fresh();g.waves={{{'Tank',1,100}},{{'Walker',1}}};assert(g:action(7,'autoSkip',{active=true}));g:update(30);assert(g.wave==0)
 assert(g:action(7,'start',{}));g:update(.1);local first=g.enemies.units[g.serial]
 g:update(3.2);assert(g.wave==2 and g.phase=='Combat' and first.hp>0 and g.completedWaves==0)
 g:update(.1);for _,e in pairs(g.enemies.units) do g.combat.enemy(g,e,e.hp) end;g:update(.1)
 assert(g.phase=='Victory' and not g.autoSkip and g.completedWaves==2)
 g:action(7,'restart',{});assert(g.speed==1 and not g.autoSkip and g.realTime==0)
end)
test('1x to 5x speed scales defense simulation while station timing and hold heartbeat remain real-time',function()
 local a,b=fresh(),fresh();for _,g in ipairs({a,b}) do g.waves={{{'Tank',10,1000}}};g:action(7,'start',{}) end
 assert(not b:action(8,'speed',{value=5}));for _,v in ipairs({0,6,1.5,0/0,math.huge}) do assert(not b:action(7,'speed',{value=v})) end
 assert(b:action(7,'speed',{value=5}));a:update(.1);b:update(.1);assert(math.abs(b.time-a.time*5)<1e-6 and a.realTime==b.realTime)
 b:setPlayerPosition(7,b.config.Stations.Blacksmith);b:action(7,'miniStart',{kind='Blacksmith'});local s=b.minigames.sessions[7];local start=s.startTime
 b:update(.1);assert(b.minigames:clock()-start<.2 and b.time>.9)
 assert(b:snapshot().speed==5 and b:snapshot().minigames.active.serverTime==b.realTime)
end)
test('All 16 wall masks classify and adjacency responds to removal',function()
 local W=require('../src/ReplicatedStorage/Shared/WallVisuals');local g=fresh()
 place(g,'Wall',10,10);assert(W.kind(W.mask(g.grid,10,10))=='End')
 place(g,'Wall',10,9);place(g,'Wall',11,10);assert(W.kind(W.mask(g.grid,10,10))=='Corner')
 place(g,'Wall',10,11);assert(W.kind(W.mask(g.grid,10,10))=='TJunction')
 place(g,'Wall',9,10);assert(W.kind(W.mask(g.grid,10,10))=='Intersection')
 g:action(7,'sell',{x=9,z=10});g:action(7,'sell',{x=11,z=10});assert(W.kind(W.mask(g.grid,10,10))=='Straight')
 for mask=0,15 do assert(table.find({'End','Straight','Corner','TJunction','Intersection'},W.kind(mask))) end
end)
test('Intermediate clears preserve station progress; final victory settles validated partial progress at 5x',function()
 local g=fresh();g.waves={{{'Tank',1,1000}},{{'Walker',1}}};g:action(7,'start',{});g:update(.1)
 g:setPlayerPosition(7,g.config.Stations.Mining);assert(g:action(7,'miniStart',{kind='Mining'}))
 local s=g.minigames.sessions[7];g:update(.2);assert(g:action(7,'miniInput',{sessionID=s.id,input=s.target}));assert(s.score==1)
 g:action(7,'speed',{value=5});for _,e in pairs(g.enemies.units) do g.combat.enemy(g,e,e.hp) end;g:update(.1)
 assert(g.phase=='Combat' and g.wave==2 and g.minigames.sessions[7]==s)
 for _,e in pairs(g.enemies.units) do g.combat.enemy(g,e,e.hp) end;g:update(.1)
 assert(g.phase=='Victory' and not g.minigames.sessions[7]);assert(g.minigames.results[7].reward==10)
 assert(not g:action(7,'miniInput',{sessionID=s.id,input=s.target}));assert(not g:action(7,'miniStart',{kind='Mining'}))
end)
print('RESULT',passed,'polish and milestone tests passed')
