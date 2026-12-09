local Game=require('./GameFixture')
local R=require('../src/ReplicatedStorage/Shared/RoutePresentation')
local count=0
local function test(name,fn) fn();count+=1;print('PASS',name) end
local function new()
 local g=Game.new(7,{GenerateTerrain=true,MapSeed=5,TerrainLayout='River',PortalExpansion=true});g.money=100000;return g
end
local function verify(g,route)
 assert(route.path[1]==g.grid:key(route.x,route.z));assert(route.path[#route.path]==g.grid:key(g.grid.goal.x,g.grid.goal.z))
 for i,k in ipairs(route.path) do
  local x,z=(k-1)%g.grid.n+1,math.floor((k-1)/g.grid.n)+1;assert(g.grid:available(x,z) and not g.grid.walls[k])
  if i>1 then local prev=route.path[i-1];assert(math.abs((prev-1)%g.grid.n-(k-1)%g.grid.n)+math.abs(math.floor((prev-1)/g.grid.n)-math.floor((k-1)/g.grid.n))==1) end
 end
end
local function launch(g,wave) g.wave=wave;g.phase='Combat';g.portals:update() end

test('Primary preview keeps legacy path fields and exact Core endpoint',function()
 local g=new();local s=g:snapshot();assert(#s.portalRoutes==1);local p=s.portalRoutes[1];verify(g,p)
 assert(p.id=='Primary' and p.colorIndex==1 and table.concat(p.path,',')==table.concat(s.path,',') and p.mode==s.routeMode)
end)
test('Every forming and active portal receives a distinct valid river-crossing preview',function()
 local g=new();launch(g,6);launch(g,11);g.realTime=12;g.portals:update();launch(g,16)
 local s=g:snapshot();assert(#s.portalRoutes==4);local states={};local colors={}
 for _,p in ipairs(s.portalRoutes) do verify(g,p);assert(not colors[p.colorIndex]);colors[p.colorIndex]=true;states[p.state]=(states[p.state] or 0)+1 end
 assert(states.Active==3 and states.Warning==1)
end)
test('Reserved dormant sockets remain hidden until warning begins',function()
 local g=new();assert(#g.grid.portalSites>0 and #g:snapshot().portalRoutes==1)
 launch(g,6);assert(#g:snapshot().portalRoutes==2)
end)
test('Activation IDs keep portal colors stable across new portals and warning transitions',function()
 local g=new();g.random=function(_,hi) return hi end;launch(g,6);local before=g:snapshot().portalRoutes;local id=before[2].id;local color=before[2].colorIndex
 g.random=function() return 1 end;launch(g,11);g.realTime=12;g.portals:update();local found=false
 for _,p in ipairs(g:snapshot().portalRoutes) do if p.id==id then assert(p.colorIndex==color and p.state=='Active');found=true end end;assert(found)
end)
test('Structural edits reroute every entrance using the same cached Walker fields',function()
 local g=new();launch(g,6);local before=g:snapshot();local rebuilds=g.nav.rebuilds;g:snapshot();assert(g.nav.rebuilds==rebuilds)
 local target=nil
 for _,p in ipairs(before.portalRoutes) do for i=3,#p.path-2 do local k=p.path[i];local x,z=(k-1)%40+1,math.floor((k-1)/40)+1
  if not g.grid:isMarker(x,z) then local ok=g:action(7,'place',{kind='Wall',x=x,z=z});if ok then target=k;break end end
 end;if target then break end end
 assert(target);local after=g:snapshot();for _,p in ipairs(after.portalRoutes) do verify(g,p);for _,k in ipairs(p.path) do assert(k~=target) end end
 assert(g.nav.rebuilds>rebuilds and g.nav.rebuilds<=rebuilds+2)
end)
test('Route presentation merges shared segments and retains every origin branch',function()
 local s={portalRoutes={{id='Primary',colorIndex=1,state='Active',path={1,2,3,4}},{id='Portal1',colorIndex=2,state='Warning',path={6,2,3,4}}}}
 local p=R.plan(s,4,5);assert(#p.routes==2 and #p.segments==4)
 local shared=0;local unique={};for _,e in ipairs(p.segments) do if e.shared then shared+=1;assert(e.state=='Active') else unique[e.colorIndex]=true end end
 assert(shared==2 and unique[1] and unique[2])
end)
test('Geometry fingerprint tracks secondary edits and warning activation',function()
 local s={portalRoutes={{id='Primary',colorIndex=1,state='Active',path={1,2}},{id='Portal1',colorIndex=2,state='Warning',path={6,2}}}}
 local a=R.plan(s,4,5).key;s.portalRoutes[2].path={6,7,3,2};local b=R.plan(s,4,5).key;assert(a~=b)
 s.portalRoutes[2].state='Active';assert(R.plan(s,4,5).key~=b)
end)
test('Presentation handles legacy, empty, dormant and invalid paths without fake cross-map beams',function()
 assert(#R.plan({path={1,2},routeMode='Combat'},4,5).segments==1)
 assert(#R.plan({portalRoutes={}},4,5).routes==0)
 assert(#R.plan({portalRoutes={{state='Dormant',path={1,2}},{state='Active',path={1,16}},{state='Active',path={0,1}},{state='Active',path={}}}},4,5).segments==0)
end)
test('Maximum portal count and distinct palette remain bounded; siege shows only primary',function()
 local g=new();for wave=6,40 do launch(g,wave) end;assert(#g:snapshot().portalRoutes==5)
 local colors={};for _,p in ipairs(g:snapshot().portalRoutes) do colors[p.colorIndex]=true end;local n=0;for _ in pairs(colors) do n+=1 end;assert(n==5)
 g.siege={snapshot=function() return {} end};assert(#g:snapshot().portalRoutes==1)
end)
test('Reset removes stale portal trails and does not change wave budget or rewards',function()
 local g=new();launch(g,6);local before=g.money;local kills=g.kills;for _=1,3 do g:snapshot() end;assert(g.money==before and g.kills==kills)
 g.phase='Defeat';assert(g:action(7,'restart',{}));local s=g:snapshot();assert(#s.portalRoutes==1 and #R.plan(s,40,5).routes==1)
end)
print('RESULT',count,'multi-portal preview and presentation tests passed')
