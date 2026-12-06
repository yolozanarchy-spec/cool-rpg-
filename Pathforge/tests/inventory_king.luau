local Game=require('../src/ServerScriptService/Services/GameService')
local Collection=require('../src/ServerScriptService/Services/CollectionService')
local Catalog=require('../src/ReplicatedStorage/Shared/CollectionDefinitions')
local Guide=require('../src/ReplicatedStorage/Shared/TowerGuide')
local Royal=require('../src/ReplicatedStorage/Shared/RoyalUnitDefinitions')
local Placement=require('../src/ReplicatedStorage/Shared/PlacementRules')
local passed=0
local function test(name,fn) local ok,why=pcall(fn);if not ok then error('FAIL '..name..': '..tostring(why),0) end;passed+=1;print('PASS',name) end
local function near(a,b) assert(math.abs(a-b)<1e-6,tostring(a)..' ~= '..tostring(b)) end
local function fresh(config) local g=Game.new(7,config);g.money=100000;return g end
local function tower(g,kind,x,z)
 local ok,why=g:action(7,'place',{kind=kind,x=x or 8,z=z or 8});assert(ok,why);return g.grid.towers[g.grid:key(x or 8,z or 8)]
end
local function enemy(g,kind,x,z) g.enemies:spawn(kind);local e=g.enemies.units[g.serial];e.x=x;e.z=z;return e end
local function royal(g,t,index)
 for _=1,index do assert(g.summons:spawn(t)) end
 local s=g.summons.units[g.serial];return s
end

test('Chest duplicate Brawlers retain independent IDs, normal/mutated state and equipped stats',function()
 local c=Collection.new();c.profiles[7]=Collection.fresh();c.profiles[7].coins=1000
 c.random=function() return table.find(Catalog.Active,'Brawler') end
 assert(c:action(7,'crate',{},false));assert(c:action(7,'crate',{},false))
 local p=c.profiles[7];local a=p.units[#p.units-1];local b=p.units[#p.units]
 assert(a.kind=='Brawler' and b.kind=='Brawler' and a.id~=b.id)
 assert(c:action(7,'mutate',{unitID=a.id,mutation='Giant'},false));assert(b.mutation=='')
 assert(c:action(7,'equip',{unitID=a.id,slot=1},false));assert(c:action(7,'equip',{unitID=b.id,slot=2},false))
 local g=Game.new(7,{Loadout=c:freezeLoadout(7)});g.money=10000
 assert(g:action(7,'place',{slot=1,x=8,z=8}));assert(g:action(7,'place',{slot=2,x=12,z=8}))
 assert(g.grid.towers[g.grid:key(8,8)].hp==1500 and g.grid.towers[g.grid:key(12,8)].hp==500 and g.towerDefs.Brawler.Health==500)
end)
test('Every playable unit has a real description and every numeric base stat appears in its guide',function()
 local g=fresh();assert(#Catalog.Active==10 and #Catalog.Catalogue==16)
 for _,kind in ipairs(Catalog.Active) do
  assert(type(Guide.descriptions[kind])=='string' and #Guide.descriptions[kind]>50)
  local entries=Guide.entries(kind);local seen={};local count=0
  for _,row in ipairs(entries) do assert(not seen[row.key] and row.value==g.towerDefs[kind][row.key] and #row.text>0);seen[row.key]=true end
  for key,value in pairs(g.towerDefs[kind]) do if type(value)=='number' then count+=1;assert(seen[key],'Missing '..kind..'.'..key) end end
  assert(#entries==count)
 end
 local roster=Guide.roster('King');assert(#roster==3)
 for i,row in ipairs(roster) do local d=Royal.Types[Royal.Order[i]];assert(row.health==g.towerDefs.King.SummonHealth*d.Health and row.armour==d.Armour);near(row.range,g.towerDefs.King.Range*d.Range) end
 assert(#Guide.roster('Summoner')==0)
end)
test('King cycles all three allied types from the customized Core rather than its own placement',function()
 local g=fresh();g.grid.goal={x=30,z=30};local t=tower(g,'King',8,8)
 for i=1,3 do assert(g.summons:spawn(t));local s=g.summons.units[g.serial]
  assert(s.kind==Royal.Order[i] and s.marching and s.ownerID==t.id and s.x==30 and s.z==30)
  near(s.maxHP,t.stats.SummonHealth*Royal.Types[s.kind].Health);assert(s.hp==s.maxHP)
 end
 assert(g.summons:count(t.id)==3)
end)
test('Existing Summoner keeps its local sentinels and does not gain Core marching behavior',function()
 local g=fresh();local t=tower(g,'Summoner',8,8);assert(g.summons:spawn(t));local s=g.summons.units[g.serial]
 assert(s.kind=='Sentinel' and not s.marching and s.x==8 and s.z==8 and s.hp==60)
 g.spatial:rebuild(g.enemies.units);g.summons:update(.1);assert(s.x==8 and s.z==8 and #g:snapshot().allyMarkers==0)
end)
test('Royal troops follow a cardinal maze route and never pass through indestructible walls',function()
 local g=fresh();g.grid.goal={x=12,z=20};local t=tower(g,'King',8,8)
 for z=18,22 do tower(g,'Wall',8,z) end
 local s=royal(g,t,1);local detoured=false
 for _=1,300 do
  g.time+=.1;g.spatial:rebuild(g.enemies.units);g.summons:update(.1)
  local x,z=math.floor(s.x+.5),math.floor(s.z+.5)
  assert(not g.grid.walls[g.grid:key(x,z)] and g.grid:available(x,z))
  if z<=17 or z>=23 then detoured=true end
 end
 assert(detoured);near(s.x,g.grid.spawn.x);near(s.z,g.grid.spawn.z)
 assert(g.summons.nav.builds==1)
end)
test('Royal Archers fire at range from the Core while melee troops advance toward enemies',function()
 local g=fresh();g.grid.goal={x=20,z=20};local t=tower(g,'King',8,8);local archer=royal(g,t,3)
 local e=enemy(g,'Tank',16,20);g.spatial:rebuild(g.enemies.units);g.summons:update(.1)
 near(e.hp,250-t.stats.SummonDamage*Royal.Types.RoyalArcher.Damage)
 assert(archer.attacking and archer.x==20 and archer.z==20)
 for _,s in pairs(g.summons.units) do if s.kind~='RoyalArcher' then assert(s.x<20 and not s.attacking) end end
end)
test('Enemies retaliate against Royal troop health, respect armour, and dead allies are removed',function()
 local g=fresh();g.grid.goal={x=20,z=20};local t=tower(g,'King');local guard=royal(g,t,1)
 local e=enemy(g,'Tank',20,20);g.spatial:rebuild(g.enemies.units);g.enemies:update(.1)
 assert(e.friendID==guard.id and guard.hp==200-(g.enemyDefs.Tank.Damage-3))
 for _=1,20 do if guard.hp<=0 then break end;e.cooldown=0;g.enemies:update(.1) end
 assert(guard.hp<=0);g.summons:update(.1);assert(not g.summons.units[guard.id])
end)
test('Royal damage/kill XP, mutation multipliers, bounty and owner-healing use the owning King',function()
 local g=fresh();g.grid.goal={x=20,z=20};local t=tower(g,'King');t.mutation='Prodigy';t.perks={soulRepair=true,bounty=true};t.stats=g.upgrade.stats(t,g.towerDefs,g.statDefs);t.hp=100
 royal(g,t,1);local e=enemy(g,'Walker',20,20);e.hp=1;g.spatial:rebuild(g.enemies.units)
 local money=g.money;g.summons:update(.1);assert(e.hp==0 and t.xp==2 and t.hp==110 and g.money==money+e.reward+2)
 g.summons:update(.1);assert(t.xp==2 and g.money==money+e.reward+2 and g.kills==1)
end)
test('King summon health milestones preserve each troop class scale and existing wounds',function()
 local g=fresh();local t=tower(g,'King');royal(g,t,3)
 local guard,archer
 for _,s in pairs(g.summons.units) do if s.kind=='RoyalGuard' then guard=s elseif s.kind=='RoyalArcher' then archer=s end end
 guard.hp=150;t.level=10;t.perkChoices={'elite'}
 assert(g:action(7,'milestone',{x=t.x,z=t.z,id='elite'}))
 assert(guard.maxHP==350 and guard.hp==300);near(archer.maxHP,84)
 t.upgrades.SummonLimit=9;t.stats=g.upgrade.stats(t,g.towerDefs,g.statDefs)
 for _=1,20 do g.summons:spawn(t) end;assert(g.summons:count(t.id)==g.config.MaxSummonsPerTower)
end)
test('Global Royal army cap is enforced across Kings and a freed slot resumes the correct roster',function()
 local g=fresh();local last
 for i=1,7 do local t=tower(g,'King',4+i*3,8);for _=1,6 do g.summons:spawn(t) end;last=t end
 assert(g.summons:marchingCount()==36 and not last.rosterIndex and not g.summons:spawn(last))
 local _,s=next(g.summons.units);s.hp=0;g.summons:update(.1)
 assert(g.summons:spawn(last));local replacement=g.summons.units[g.serial]
 assert(replacement.kind=='RoyalGuard' and g.summons:marchingCount()==36)
end)
test('Royal navigation shares bounded fields, ignores HP-only invalidations and rebuilds for walls',function()
 local g=fresh();local nav=g.summons.nav;local portal=g.grid:key(g.grid.spawn.x,g.grid.spawn.z)
 nav:beginStep();local field=nav:field(portal);assert(nav.builds==1)
 g.grid:touch();nav:beginStep();assert(nav:field(portal)==field and nav.builds==1)
 for i=1,20 do nav:field(g.grid:key(i+2,10)) end
 assert(nav.builtThisStep==g.config.AllyFieldBudget)
 for row=11,16 do nav:beginStep();for i=1,8 do nav:field(g.grid:key(i+2,row)) end end
 assert(#nav.order<=16 and nav:field(portal)==field)
 tower(g,'Wall',20,20);nav:beginStep();assert(nav:field(portal)~=field and not nav:walkable(g.grid:key(20,20)))
end)
test('Combat construction cannot cover or trap Royal troops, and client prediction agrees',function()
 local g=fresh();local t=tower(g,'King');local s=royal(g,t,1)
 for _,at in ipairs({{4,4},{5,4},{6,4},{4,5},{6,5},{4,6},{6,6}}) do tower(g,'Wall',at[1],at[2]) end
 s.x=5;s.z=5;g.phase='Combat';local money=g.money;local free=g.freeWallsRemaining
 assert(not g:action(7,'place',{kind='Brawler',x=5,z=5}));assert(not g:action(7,'place',{kind='Wall',x=5,z=6}))
 assert(not Placement.validate(g:snapshot(),'Wall',5,6,g.config,g.towerDefs))
 assert(g.money==money and g.freeWallsRemaining==free)
 s.nextKey=g.grid:key(10,10);assert(not g:action(7,'place',{kind='Wall',x=10,z=10}))
end)
test('Destroying King dismisses only its own army, leaving another Summoner independent',function()
 local g=fresh();local king=tower(g,'King');local sum=tower(g,'Summoner',12,8);royal(g,king,3);assert(g.summons:spawn(sum))
 g.building:removeTower(g.grid:key(king.x,king.z),false)
 assert(g.summons:count(king.id)==0 and g.summons:count(sum.id)==1)
end)
test('King recruitment and saved duplicate metadata round-trip without altering older collections',function()
 local c=Collection.new();c.profiles[7]=Collection.fresh();assert(c:action(7,'recruit',{kind='King'},false))
 local id=c.profiles[7].units[#c.profiles[7].units].id;assert(c:action(7,'mutate',{unitID=id,mutation='Farsighted'},false))
 local saved=Collection.sanitize(c.profiles[7]);assert(#saved.units==8 and saved.units[8].kind=='King' and saved.units[8].mutation=='Farsighted' and saved.units[1].kind=='Brawler')
end)
test('An actual King-only defense marches into a live wave and wins through allied combat',function()
 local g=fresh();local t=tower(g,'King');g.waves={{{'Walker',5}}};assert(g:action(7,'start',{}))
 for _=1,800 do g:update(.1);if g.phase~='Combat' then break end end
 assert(g.phase=='Victory' and g.kills==5 and g.leaks==0 and g.health==100 and t.xp>0)
end)
print('RESULT',passed,'grid inventory, base-stat guide and King army tests passed')
