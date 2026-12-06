-- Pure simulation observation for the new capped army. Excludes Roblox rendering/network/UI.
local Game=require('../src/ServerScriptService/Services/GameService')
local function scenario(count,speed)
 math.randomseed(7240+count);local g=Game.new(7);g.money=100000
 for i=1,6 do
  assert(g:action(7,'place',{kind='King',x=4+i*4,z=8}));local t=g.grid.towers[g.grid:key(4+i*4,8)]
  for _=1,6 do g.summons:spawn(t) end
 end
 for _=1,count do g.enemies:spawn('Tank',50) end
 g.phase='Combat';g.speed=speed;local steps=200/speed;local timings={};local peak=0
 for i=1,steps do
  local before=os.clock();g:update(.1);timings[i]=(os.clock()-before)*1000
  local live=g.summons:marchingCount();peak=math.max(peak,live);assert(live<=36)
 end
 table.sort(timings)
 print(string.format('King simulation only: %dx / %.1fs game time / %d starting enemies / peak %d Royal allies; %.2fms median / %.2fms p95 / %.2fms worst per real tick; %d shared ally fields built',speed,g.time,count,peak,timings[math.ceil(steps*.5)],timings[math.ceil(steps*.95)],timings[steps],g.summons.nav.builds))
 local hp=0;for _,e in pairs(g.enemies.units) do hp+=e.hp end
 return {money=g.money,kills=g.kills,health=g.health,enemyHP=hp}
end
for _,count in ipairs({50,100}) do
 local normal=scenario(count,1);local fast=scenario(count,5)
 for key,value in pairs(normal) do assert(math.abs(value-fast[key])<1e-4,'Army speed changed outcome: '..key..' '..value..' / '..fast[key]) end
end
print('Boundary: synthetic army timings are not Studio FPS, viewport, replication, physics or save-budget measurements.')
