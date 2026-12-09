local Game=require('../src/ServerScriptService/Services/GameService')
local Terrain=require('../src/ServerScriptService/Services/TerrainService')
local D=require('../src/ReplicatedStorage/Shared/BuildingDefinitions')
local P=require('../src/ReplicatedStorage/Shared/PlacementRules')
local Lobby=require('../src/ServerScriptService/Services/LobbyService')
local Collection=require('../src/ServerScriptService/Services/CollectionService')
local count=0
local function test(name,fn) fn();count+=1;print('PASS',name) end
local function new(options) local g=Game.new(7,options);g.money=100000;return g end
local function build(g) assert(g:action(7,'buildMode',{active=true})) end
local function place(g,kind,x,z) local ok,why=g:action(7,'place',{kind=kind,x=x,z=z});assert(ok,why);return g.grid.supplies[g.grid:key(x,z)] or g.grid.walls[g.grid:key(x,z)] or g.grid.towers[g.grid:key(x,z)] end
local function same(a,b) assert(a==b,tostring(a)..' ~= '..tostring(b)) end
local function signature(grid) local out={};for k,v in pairs(grid.terrain) do table.insert(out,tostring(k)..v) end;table.sort(out);return table.concat(out,';') end

test('Every match starts outside Build Mode; owner, boolean and placement authority are enforced',function()
 local g=new();local money=g.money;same(g:snapshot().buildMode,false)
 assert(not g:action(7,'place',{kind='Brawler',x=8,z=8}));assert(not g:action(8,'buildMode',{active=true}));assert(not g:action(7,'buildMode',{active='yes'}));same(g.money,money)
 build(g);place(g,'Brawler',8,8);assert(g:action(7,'buildMode',{active=false}));assert(not g:action(7,'place',{kind='Wall',x=9,z=8}));assert(not P.validate(g:snapshot(),'Wall',9,8,g.config,g.towerDefs))
end)
test('Build Mode never pauses combat and can change during continuous waves',function()
 local g=new();assert(g:action(7,'start',{}));g:update(.1);local time=g.time;build(g);g:update(.1);assert(g.time>time and g.phase=='Combat');place(g,'Road',12,12);assert(g:action(7,'buildMode',{active=false}));g:update(.1);assert(g.time>time+.1);build(g);g.health=0;g:update(.1);same(g.phase,'Defeat');same(g.buildModes[7],false)
end)
test('Gates block enemy routes, admit allies and cannot mount a tower',function()
 local g=new();build(g);local money=g.money;place(g,'Gate',8,8);same(g.money,money-60)
 local k=g.grid:key(8,8);assert(not g.grid:walkable(k,false) and g.grid:walkable(k,true));g.summons.nav:beginStep();assert(g.summons.nav:walkable(k));assert(not g:action(7,'place',{kind='Sniper',x=8,z=8}))
 local profile=table.clone(g.enemyDefs.Walker);profile.Name='Walker';local route=g.nav:route(g.grid:key(7,8),profile);for _,v in ipairs(route) do assert(v~=k) end
end)
test('A gate cannot seal the only enemy route, and failed structures spend nothing',function()
 local g=new();build(g);place(g,'Wall',1,19);place(g,'Wall',1,21);local money=g.money
 assert(not g:action(7,'place',{kind='Gate',x=2,z=20}));same(g.money,money);assert(not g.grid.walls[g.grid:key(2,20)])
 assert(not P.validate(g:snapshot(),'Gate',2,20,g.config,g.towerDefs))
end)
test('Spikes apply actual damage with game-time cooldown and once-only kill rewards',function()
 local g=new();build(g);place(g,'Spikes',8,8);g.enemies:spawn('Walker');local e;for _,v in pairs(g.enemies.units) do e=v end;e.x=8;e.z=8;e.hp=15
 g.supplies:update(.1);same(e.hp,5);local money=g.money;g.supplies:update(.1);same(e.hp,5)
 g.time=.8;g.supplies:update(.1);same(e.hp,0);same(g.kills,1);same(g.money,money+e.reward);g.supplies:update(.1);same(g.kills,1)
end)
test('Spike cooldown is per enemy; allied troop health is unaffected',function()
 local g=new();build(g);place(g,'Spikes',8,8);local king=place(g,'King',10,10);g.summons:spawn(king);local ally;for _,u in pairs(g.summons.units) do ally=u end;ally.x=8;ally.z=8;local hp=ally.hp
 for _=1,2 do g.enemies:spawn('Tank') end;for _,e in pairs(g.enemies.units) do e.x=8;e.z=8 end;g.supplies:update(.1)
 same(ally.hp,hp);for _,e in pairs(g.enemies.units) do same(e.hp,e.maxHP-10) end
end)
test('Teleporter endpoints pair independently and never transport enemies',function()
 local g=new();build(g);local a=place(g,'Teleporter',4,4);local b=place(g,'Teleporter',30,30);local c=place(g,'Teleporter',5,5)
 same(a.peer,g.grid:key(30,30));same(b.peer,g.grid:key(4,4));same(c.peer,nil)
 local profile=table.clone(g.enemyDefs.Walker);profile.Name='Walker';local path=g.nav:route(g.grid:key(4,4),profile)
 for i=2,#path do local prev,at=path[i-1],path[i];local ax,az=(prev-1)%40,math.floor((prev-1)/40);local bx,bz=(at-1)%40,math.floor((at-1)/40);same(math.abs(ax-bx)+math.abs(az-bz),1) end
end)
test('Allied shared fields choose teleporter edges; movement jumps and observes cooldown',function()
 local g=new();build(g);place(g,'Teleporter',4,4);place(g,'Teleporter',30,20);local king=place(g,'King',10,10);g.summons:spawn(king)
 local s;for _,u in pairs(g.summons.units) do s=u end;s.x=4;s.z=4;g.grid.spawn={x=35,z=20};g.grid:touch();g.spatial:rebuild({});g.summons:update(.1)
 same(s.x,30);same(s.z,20);assert(s.teleportAt==3)
 assert(not g.supplies:teleport(s,g.grid:key(30,20),g.grid:key(4,4)));g.time=3;assert(g.supplies:teleport(s,g.grid:key(30,20),g.grid:key(4,4)))
end)
test('Removing a teleporter unlinks its partner, invalidates routes and refunds only paid cost',function()
 local g=new();build(g);place(g,'Teleporter',4,4);local b=place(g,'Teleporter',30,20);g.summons.nav:beginStep();local old=g.summons.nav:field(g.grid:key(35,20));local money=g.money
 assert(not g:action(8,'removeSupply',{x=4,z=4}));assert(g:action(7,'removeSupply',{x=4,z=4}));same(b.peer,nil);same(g.money,money+84)
 g.summons.nav:beginStep();assert(g.summons.nav:field(g.grid:key(35,20))~=old)
end)
test('Roads increase Royal movement without affecting enemy speed',function()
 local g=new();build(g);place(g,'Road',8,8);same(g.supplies:speed(8,8),1.3);same(g.supplies:speed(9,8),1)
 local king=place(g,'King',10,10);g.summons:spawn(king);local s;for _,u in pairs(g.summons.units) do s=u end;s.x=8;s.z=8;s.kind='RoyalSwordsman';g.grid.spawn={x=12,z=8};g.grid:touch();g.spatial:rebuild({});g.summons:update(.1)
 assert(math.abs(s.x-8-11/4*.1*1.3)<.0001 and s.z==8)
end)
test('Supply limits, collisions, ownership and mode checks precede spending',function()
 local g=new();build(g);place(g,'Spikes',8,8);local money=g.money;assert(not g:action(7,'place',{kind='Road',x=8,z=8}));same(g.money,money)
 assert(g:action(7,'buildMode',{active=false}));assert(not g:action(7,'removeSupply',{x=8,z=8}));same(g.money,money)
 build(g);for i=1,11 do place(g,'Spikes',i+3,6) end;money=g.money;assert(not g:action(7,'place',{kind='Spikes',x=16,z=6}));same(g.money,money)
end)
test('Seeded light maps reproduce exactly and contain only three or four obstacle groups',function()
 for seed=1,60 do local a=new({GenerateTerrain=true,MapSeed=seed,TerrainLayout='Trees'});local b=new({GenerateTerrain=true,MapSeed=seed,TerrainLayout='Trees'});same(signature(a.grid),signature(b.grid));assert(#a.grid.terrainObjects>=3 and #a.grid.terrainObjects<=4);assert(a.grid:reachable()) end
end)
test('River generation retains two crossings and valid routes from every reserved portal',function()
 for seed=1,20 do local g=new({GenerateTerrain=true,MapSeed=seed,TerrainLayout='River'});same(g.grid.terrainKind,'River');local bridges=0;local water=0
  for _,kind in pairs(g.grid.terrain) do if kind=='Bridge' then bridges+=1 elseif kind=='Water' then water+=1 end end;same(bridges,8);assert(water>0 and g.grid:reachable());same(#g.grid.terrainObjects,0)
 end
end)
test('Terrain blocks placement equally in prediction and server with no charge',function()
 local g=new({GenerateTerrain=true,MapSeed=2,TerrainLayout='River'});build(g);local money=g.money
 for _,kind in ipairs({'Wall','Gate','Spikes','Road','Teleporter','Brawler'}) do assert(not P.validate(g:snapshot(),kind,20,20,g.config,g.towerDefs));assert(not g:action(7,'place',{kind=kind,x=20,z=20})) end;same(g.money,money)
 assert(P.validate(g:snapshot(),'Road',20,12,g.config,g.towerDefs));place(g,'Road',20,12)
end)
test('Dormant portal cells and routes cannot be built over or permanently enclosed',function()
 local g=new({GenerateTerrain=true,MapSeed=3,TerrainLayout='Trees'});build(g);local p=g.grid.portalSites[1];local money=g.money
 assert(not g:action(7,'place',{kind='Wall',x=p.x,z=p.z}));same(g.money,money)
 for _,d in ipairs({{-1,0},{1,0},{0,-1}}) do place(g,'Wall',p.x+d[1],p.z+d[2]) end
 money=g.money;assert(not g:action(7,'place',{kind='Wall',x=p.x,z=p.z+1}));same(g.money,money)
 assert(not P.validate(g:snapshot(),'Wall',p.x,p.z+1,g.config,g.towerDefs))
end)
test('Core relocation rejects proximity to future portals',function()
 local g=new({GenerateTerrain=true,MapSeed=3,TerrainLayout='Trees'});build(g);local p=g.grid.portalSites[1];local old=g.grid.goal
 assert(not g:action(7,'goal',{x=p.x+1,z=p.z}));same(g.grid.goal,old)
end)
test('Portal cadence is five or ten waves, owner-only and locked at wave one',function()
 local g=new({GenerateTerrain=true,MapSeed=1,PortalExpansion=true});assert(not g:action(8,'portalInterval',{value=10}));assert(not g:action(7,'portalInterval',{value=7}));assert(g:action(7,'portalInterval',{value=10}));same(g.portals.interval,10)
 assert(g:action(7,'start',{}));assert(not g:action(7,'portalInterval',{value=5}));g.wave=10;g.portals:update();same(#g.portals:active(),1);g.wave=11;g.portals:update();same(g.portals.serial,1)
end)
test('Every fifth launched wave schedules another random distinct interior portal',function()
 local g=new({GenerateTerrain=true,MapSeed=1,PortalExpansion=true});g.phase='Combat';g.wave=5;g.portals:update();same(g.portals.serial,0)
 g.wave=6;g.portals:update();same(g.portals.serial,1);g.portals:update();same(g.portals.serial,1)
 g.wave=11;g.portals:update();same(g.portals.serial,2);local warnings=0;for _,p in ipairs(g.grid.portalSites) do if p.state=='Warning' then warnings+=1;assert(p.x>1 and p.x<40 and p.z>1 and p.z<40) end end;same(warnings,2)
end)
test('Portal warning uses real time at 5x and activation does not add enemies',function()
 local g=new({GenerateTerrain=true,MapSeed=1,PortalExpansion=true});g.phase='Combat';g.wave=6;g.speed=5;g.portals:update();g.realTime=11.9;g.portals:update();same(#g.portals:active(),1)
 g.realTime=12;g.portals:update();same(#g.portals:active(),2);same(g.enemies:count(),0)
 local first=g.portals:nextSpawn();local second=g.portals:nextSpawn();assert(first~=second)
end)
test('Existing wave budget is split across active portals and retains exact wave IDs',function()
 local g=new({GenerateTerrain=true,MapSeed=1,PortalExpansion=true});g.phase='Combat';g.wave=6;g.portals:update();g.realTime=12;g.portals:update();g.wave=0;g.phase='Preparation';g.waves={{{'Tank',4,1000}}};assert(g:action(7,'start',{}))
 for _=1,40 do g:update(.1) end
 same(g.enemies:count(),4);local origins={};local n=0;for _,e in pairs(g.enemies.units) do same(e.waveID,1);local key=e.spawnX..':'..e.spawnZ;if not origins[key] then origins[key]=true;n+=1 end end;same(n,2)
 same(g.waveService.records[1].total,4);same(g.waveService.records[1].pending,0)
end)
test('Expansion is disabled in siege and has a bounded portal count',function()
 local g=new({GenerateTerrain=true,MapSeed=1,PortalExpansion=true});g.phase='Combat';g.siege={};g.wave=6;g.portals:update();same(g.portals.serial,0);g.siege=nil
 for wave=6,60 do g.wave=wave;g.portals:update() end;same(g.portals.serial,4)
end)
test('Reset removes supplies, warnings and Build Mode while reproducing the match seed',function()
 local g=new({GenerateTerrain=true,MapSeed=9,TerrainLayout='River',PortalExpansion=true});local shape=signature(g.grid);build(g);place(g,'Road',9,20);g.phase='Combat';g.wave=6;g.portals:update();g.phase='Defeat';assert(g:action(7,'restart',{}))
 same(g.buildModes[7],false);same(next(g.grid.supplies),nil);same(g.portals.serial,0);same(signature(g.grid),shape)
end)
test('Real lobby launches seeded terrain and portal expansion with Build Mode initially off',function()
 local c=Collection.new();c.profiles[7]=Collection.fresh();local l=Lobby.new(c);assert(l:queue(7,'Solo'));local g=l.active.game
 assert(g.config.GenerateTerrain and g.config.PortalExpansion and g.grid.seed);same(g.buildModes[7],false);assert(g.grid:reachable());assert(#g.grid.portalSites>=4)
end)
test('Actual enemies traverse river bridges and damage the Core without entering water',function()
 local g=new({GenerateTerrain=true,MapSeed=5,TerrainLayout='River'});g.phase='Combat';g.enemies:spawn('Walker');local before=g.health
 for _=1,800 do
  for _,e in pairs(g.enemies.units) do assert(g.grid:available(math.floor(e.x+.5),math.floor(e.z+.5))) end
  g:update(.1);if g.enemies:count()==0 then break end
 end
 assert(g.enemies:count()==0 and g.health<before)
end)
test('Prediction and server agree across seeded terrain and mixed construction requests',function()
 for i,layout in ipairs({'Trees','Ruins','River'}) do
  local g=new({GenerateTerrain=true,MapSeed=i+10,TerrainLayout=layout});build(g);local random=Terrain.random(i*71)
  for _=1,100 do
   local kind=({'Wall','Gate','Spikes','Teleporter','Road','Brawler'})[random(1,6)];local x,z=random(2,39),random(2,39)
   local predicted=P.validate(g:snapshot(),kind,x,z,g.config,g.towerDefs)
   local actual,why=g:action(7,'place',{kind=kind,x=x,z=z})
   assert(predicted==actual,layout..' '..kind..' '..x..','..z..': '..tostring(predicted)..' vs '..tostring(actual)..' '..tostring(why))
  end
 end
end)
print('RESULT',count,'Build Mode, supplies, seeded terrain and portal expansion tests passed')
