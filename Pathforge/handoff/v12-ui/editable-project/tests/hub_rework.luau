local Collection=require('../src/ServerScriptService/Services/CollectionService')
local Query=require('../src/ReplicatedStorage/Shared/InventoryQuery')
local Hub=require('../src/ReplicatedStorage/Shared/HubRules')
local Game=require('./GameFixture')
local Grid=require('../src/ServerScriptService/Services/GridService')
local Config=require('../src/ReplicatedStorage/Shared/Config')
local Pool=require('../src/ReplicatedStorage/Shared/EntryPool')
local Lobby=require('../src/ServerScriptService/Services/LobbyService')
local count=0
local function test(name,fn) fn();count+=1;print('PASS',name) end
local function setup() local c=Collection.new();c.profiles[1]=Collection.fresh();return c,c.profiles[1] end
local function ok(value,message) assert(value,message) end
local function same(a,b) assert(a==b,tostring(a)..' ~= '..tostring(b)) end

test('Favorite and lock metadata remain independent across duplicates and save sanitization',function()
 local c,p=setup();ok(c:action(1,'favorite',{unitID='u6',active=true},false));ok(c:action(1,'lockUnit',{unitID='u6',active=true},false))
 same(p.units[6].favorite,true);same(p.units[6].locked,true);same(p.units[2].favorite,nil)
 local loaded=Collection.sanitize(p);same(loaded.units[6].favorite,true);same(loaded.units[6].locked,true);same(loaded.units[2].favorite,false)
 local snap=c:snapshot(1);snap.units[6].locked=false;same(p.units[6].locked,true)
end)
test('Flags and mutation edits reject busy, foreign and malformed requests without spending',function()
 local c,p=setup();local rev=p.revision
 for _,action in ipairs({'favorite','lockUnit','mutate','rerollMutation','clearMutation','swapMutation'}) do
  ok(not c:action(1,action,{unitID='u1',active=true,mutation='Giant',otherID='u2'},true))
 end
 ok(not c:action(1,'favorite',{unitID='u900',active=true},false));ok(not c:action(1,'lockUnit',{unitID='u1',active=1},false));same(p.revision,rev);same(p.charts,3)
end)
test('Locks protect all mutation routes but allow equipping a protected unit',function()
 local c,p=setup();ok(c:action(1,'mutate',{unitID='u1',mutation='Giant'},false));ok(c:action(1,'lockUnit',{unitID='u1',active=true},false));local charts=p.charts
 for _,action in ipairs({'mutate','rerollMutation','clearMutation','swapMutation'}) do ok(not c:action(1,action,{unitID='u1',mutation='Berserker',otherID='u2'},false)) end
 ok(not c:action(1,'swapMutation',{unitID='u2',otherID='u1'},false));same(p.charts,charts);same(p.units[1].mutation,'Giant')
 ok(c:action(1,'equip',{unitID='u1',slot=6},false));same(p.loadout[6],'u1')
end)
test('Random rerolls cost one chart and never return the current or an incompatible mutation',function()
 local c,p=setup();c.random=function() return 1 end
 ok(c:action(1,'mutate',{unitID='u5',mutation='Giant'},false));ok(c:action(1,'rerollMutation',{unitID='u5'},false))
 same(p.units[5].mutation,'Efficient');same(p.charts,1)
 ok(c:action(1,'rerollMutation',{unitID='u5'},false));same(p.units[5].mutation,'Gambler');same(p.charts,0)
 ok(not c:action(1,'rerollMutation',{unitID='u5'},false));same(p.units[5].mutation,'Gambler')
end)
test('Mutation swaps validate both roles and spend once with no partial changes',function()
 local c,p=setup();ok(c:action(1,'mutate',{unitID='u1',mutation='Berserker'},false))
 local charts=p.charts;ok(not c:action(1,'swapMutation',{unitID='u1',otherID='u5'},false));same(p.charts,charts);same(p.units[1].mutation,'Berserker')
 ok(c:action(1,'swapMutation',{unitID='u1',otherID='u2'},false));same(p.units[1].mutation,'');same(p.units[2].mutation,'Berserker');same(p.charts,charts-1)
 ok(not c:action(1,'swapMutation',{unitID='u1',otherID='u1'},false));same(p.charts,charts-1)
end)
test('Clear restores Normal for free and never removes another copy mutation',function()
 local c,p=setup();ok(c:action(1,'mutate',{unitID='u2',mutation='Giant'},false));ok(c:action(1,'mutate',{unitID='u6',mutation='Berserker'},false));local charts=p.charts
 ok(c:action(1,'clearMutation',{unitID='u2'},false));same(p.units[2].mutation,'');same(p.units[6].mutation,'Berserker');same(p.charts,charts)
 ok(not c:action(1,'clearMutation',{unitID='u2'},false));same(p.charts,charts)
end)
test('Recruit receipt identifies exactly the awarded owned unit and frozen loadouts remain isolated',function()
 local c,p=setup();c.random=function() return 1 end;local frozen=c:freezeLoadout(1)
 ok(c:action(1,'crate',{},false));local snap=c:snapshot(1);same(snap.lastRecruit.unitID,'u8');same(snap.lastRecruit.kind,'Brawler');same(snap.lastRecruit.source,'crate')
 snap.lastRecruit.kind='King';same(p.lastRecruit.kind,'Brawler')
 ok(c:action(1,'recruit',{kind='Sniper'},false));same(p.lastRecruit.unitID,'u9');same(p.lastRecruit.lastRecruit,nil)
 ok(c:action(1,'mutate',{unitID='u1',mutation='Giant'},false));same(frozen[1].mutation,'');same(frozen[1].kind,'Brawler')
end)
test('Scrollable inventory queries combine ownership filters, tower, mutation and literal search',function()
 local c,p=setup();ok(c:action(1,'favorite',{unitID='u6',active=true},false));ok(c:action(1,'mutate',{unitID='u6',mutation='Giant'},false))
 local out=Query.select(p,{filter='Equipped',kind='Sniper',mutation='Giant',search='u6'});same(#out,1);same(out[1].id,'u6')
 same(#Query.select(p,{filter='Favorites'}),1);same(#Query.select(p,{mutation='Normal'}),6)
 same(#Query.select(p,{kind='Brawler',mutation='Giant'}),0);same(#Query.select(p,{search='['}),0);same(#p.units,7)
end)
test('Inventory sorting uses numeric IDs, stable name/mutation ties and never modifies profile order',function()
 local _,p=setup();table.insert(p.units,{id='u10',kind='Brawler',mutation='Giant'});table.insert(p.units,{id='u9',kind='King',mutation=''})
 same(Query.select(p,{sort='Newest'})[1].id,'u10');same(Query.select(p,{sort='Oldest'})[1].id,'u1')
 local named=Query.select(p,{sort='Name'});same(named[1].kind,'Banker')
 local mutated=Query.select(p,{sort='Mutation'});same(mutated[#mutated].id,'u10');same(p.units[1].id,'u1')
end)
test('Quick travel reaches actual stations, preserves their proximity checks and rejects busy or forged destinations',function()
 for key in pairs(Hub.Stations) do
  local d=Hub.destination(key,false,false);ok(d);ok(Hub.contains({X=d.x,Y=3,Z=d.z}));ok(Hub.near(key,{X=d.x,Y=3,Z=d.z}))
  ok(not Hub.destination(key,true,false));ok(not Hub.destination(key,false,true))
 end
 ok(not Hub.destination('Forged',false,false));local home=Hub.destination('Lobby',false,false);same(home.x,0);same(home.z,301)
end)
test('Charts can be bought at Recruitment while mutation changes remain Shrine-only',function()
 local d=Hub.Stations.Recruit;local p={X=d.x,Y=3,Z=d.z}
 ok(Hub.permitAction('Recruit','chart',p,false));ok(not Hub.permitAction('Recruit','chart',p,true))
 ok(not Hub.permitAction('Recruit','mutate',p,false));ok(not Hub.permitAction('Recruit','chart',{X=0,Y=3,Z=281},false))
end)
test('Hub menus require the real matching station except always-available Inventory',function()
 for key,d in pairs(Hub.Stations) do
  local near={X=d.x,Y=3,Z=d.z};ok(Hub.canOpen(key,near,false));ok(Hub.contains(near))
  if key~='Inventory' then ok(not Hub.canOpen(key,{X=0,Y=3,Z=281},false));ok(not Hub.canOpen(key,near,true)) end
 end
 ok(Hub.canOpen('Inventory',nil,true));ok(not Hub.canOpen('Forged',nil,false));ok(not Hub.contains({X=999,Z=281}))
end)
test('Station transactions reject cross-station, distant and live-match claims',function()
 local m=Hub.Stations.Mutation;local mp={X=m.x,Y=3,Z=m.z};local r=Hub.Stations.Recruit;local rp={X=r.x,Y=3,Z=r.z}
 for _,action in ipairs({'mutate','rerollMutation','clearMutation','swapMutation','chart'}) do ok(Hub.permitAction('Mutation',action,mp,false));ok(not Hub.permitAction('Inventory',action,mp,false));ok(not Hub.permitAction('Mutation',action,rp,false));ok(not Hub.permitAction('Mutation',action,mp,true)) end
 for _,action in ipairs({'recruit','crate'}) do ok(Hub.permitAction('Recruit',action,rp,false));ok(not Hub.permitAction('Mutation',action,mp,false));ok(not Hub.permitAction('Recruit',action,rp,true)) end
end)
test('Each boundary offers up to four previewed open and separated entries without mutating the grid',function()
 local grid=Grid.new(Config)
 for _,boundary in ipairs({'North','South','East','West'}) do
  grid.boundary=boundary
  if not grid:available(grid.spawn.x,grid.spawn.z) then grid.spawn={x=20,z=1} end
  local previous=grid.spawn;local choices=Pool.candidates(grid,Config.MinSeparation);same(#choices,4);same(grid.spawn,previous)
  for _,p in ipairs(choices) do ok(grid:entry(p.x,p.z));ok(grid:available(p.x,p.z));ok(math.abs(grid.goal.x-p.x)+math.abs(grid.goal.z-p.z)>=Config.MinSeparation) end
 end
end)
test('Entry pool omits occupied/sealed points and random selection only uses the preview',function()
 local g=Game.new(1);g.grid.walls[g.grid:key(1,10)]={};g.grid:touch();local choices=g:entryPreview();same(#choices,3)
 g.random=function(_,hi) return hi end;ok(g:action(1,'entryChoice',{random=true}));same(g.grid.spawn.x,choices[3].x);same(g.grid.spawn.z,choices[3].z)
 local before=g.grid.spawn;ok(not g:action(2,'entryChoice',{random=true}));ok(not g:action(1,'entryChoice',{x=20,z=20}));same(g.grid.spawn,before)
end)
test('Entry changes are locked after start; overlapping waves never move the selected entry',function()
 local g=Game.new(1);ok(g:action(1,'entryChoice',{x=40,z=30}));ok(g:action(1,'start',{}));local before=g.grid.spawn
 ok(not g:action(1,'entryChoice',{random=true}));ok(g:action(1,'autoSkip',{active=true}))
 for _=1,180 do g:update(.1) end
 same(g.grid.spawn,before);same(#g:entryPreview(),0)
end)
test('Solo and siege initial entries are chosen before preparation and remain visible to participants',function()
 local c=setup();local l=Lobby.new(c);l.random=function() return 4 end;ok(l:queue(1,'Solo'));local g=l.active.game
 same(g.phase,'Preparation');same(g.grid.spawn.x,40);same(g.grid.spawn.z,30);same(#g:snapshot().entryChoices,4)
 ok(g:action(1,'buildMode',{active=true}));ok(g:action(1,'entryChoice',{x=1,z=10}));same(g.grid.spawn.x,1)
end)
print('RESULT',count,'hub, collection management, scroll queries and previewed-entry tests passed')
