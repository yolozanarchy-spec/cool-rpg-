local MiniGames=require('../src/ServerScriptService/Services/MiniGameService')
local count=0
local function test(name,fn) local ok,e=pcall(fn);if not ok then error('FAIL '..name..': '..tostring(e),0) end;count+=1;print('PASS',name) end
local function fixture()
 local g={time=0,phase='Combat',ownerID=7,money=0,serial=0,positions={},config={CellSize=4,StationRange=20},random=function() return .5 end}
 g.nextID=function(self) self.serial+=1;return self.serial end
 g.buffs={awards={},add=function(self,value) table.insert(self.awards,value) end,shield=function(self,value,duration,source) self.shieldValue=value;self.shieldDuration=duration end}
 local m=MiniGames.new(g)
 local function approach(kind) g.positions[7]=m:settings(kind).Position end
 return g,m,approach
end
test('Only combat, owner and physical range permit sessions; one active session and replay rejection',function()
 local g,m,approach=fixture();assert(not m:start(7,'Mining'));approach('Mining');g.phase='Preparation';assert(not m:start(7,'Mining'))
 g.phase='Combat';assert(not m:start(8,'Mining'));assert(m:start(7,'Mining'));assert(not m:start(7,'Blacksmith'))
 assert(not m:input(7,999,1));assert(not m:input(8,m.sessions[7].id,1));assert(not m:input(7,m.sessions[7].id,0/0))
 m:cancel(7);assert(not m:start(7,'Mining'));assert(m.cooldowns[7].Mining==60)
end)
test('Five server-timed blacksmith strikes award capped damage buff; duplicate inputs cannot score',function()
 local g,m,approach=fixture();approach('Blacksmith');assert(m:start(7,'Blacksmith'));local s=m.sessions[7]
 for round=1,5 do
  g.time=s.roundStart+s.settings.Period*s.targetCenter/2
  assert(m:input(7,s.id,0));assert(not m:input(7,s.id,0));assert(s.score==round)
  g.time=s.roundEnd;m:update(.1)
 end
 assert(not m.sessions[7]);assert(#g.buffs.awards==1 and g.buffs.awards[1].magnitude==.25 and g.buffs.awards[1].duration==20)
 assert(not m:input(7,s.id,0));assert(#g.buffs.awards==1)
end)
test('Ten mining rounds max100; duplicate/wrong/late inputs penalized; camera or respawn cannot reset cooldown',function()
 local g,m,approach=fixture();approach('Mining');m:start(7,'Mining');local s=m.sessions[7]
 for round=1,10 do
  g.time=s.roundStart+.25;assert(m:input(7,s.id,s.target));assert(not m:input(7,s.id,s.target))
  g.time=s.roundEnd;m:update(.1)
 end
 assert(g.money==100 and m.results[7].reward==100);g.positions[7]=nil;approach('Mining');assert(not m:start(7,'Mining'))
 g.time=61;m:start(7,'Mining');s=m.sessions[7];g.time=s.roundStart+.95;assert(m:input(7,s.id,s.target));assert(s.score==0)
 g.time=s.roundEnd;m:update(.1);g.time=s.roundStart+.25;assert(m:input(7,s.id,s.target%4+1));assert(s.score==0)
end)
test('Charging validates playback and sequence, three rounds grant only15 shield; failed rounds earn only completed progress',function()
 local g,m,approach=fixture();approach('CoreCharging');m:start(7,'CoreCharging');local s=m.sessions[7]
 assert(not m:input(7,s.id,s.sequence[1]));assert(m:snapshot(7).active.sequence)
 for round=1,3 do
  local sequence=table.clone(s.sequence);g.time=s.displayUntil+.01;assert(m:snapshot(7).active.sequence==nil)
  for _,node in ipairs(sequence) do g.time+=.15;assert(m:input(7,s.id,node)) end
 end
 assert(g.buffs.shieldValue==15 and g.buffs.shieldDuration==30);assert(m.results[7].score==3)
 g.time=100;m:start(7,'CoreCharging');s=m.sessions[7];g.time=s.displayUntil+.2;m:input(7,s.id,s.sequence[1]%4+1);assert(m.results[7].reward==0)
end)
test('Timeout, departure, phase end and cancellation grant no reward; future session id cannot replay',function()
 for _,reason in ipairs({'leave','timeout','phase','cancel'}) do
  local g,m,approach=fixture();approach('Mining');m:start(7,'Mining');local s=m.sessions[7]
  g.time=.25;m:input(7,s.id,s.target);assert(s.score==1)
  if reason=='leave' then g.positions[7]={x=1,z=1} elseif reason=='timeout' then g.time=s.deadline+1 elseif reason=='phase' then g.phase='Preparation' else m:cancel(7) end
  m:update(.1);assert(not m.sessions[7] and g.money==0 and m.results[7].reward==0);assert(not m:input(7,s.id,s.target))
 end
end)
test('Opt-in practice has no reward; gameplay time continues without a client completion message',function()
 local g,m,approach=fixture();g.phase='Preparation';g.config.PracticeMiniGames=true;approach('Mining');assert(m:start(7,'Mining',true));local s=m.sessions[7]
 for _=1,10 do g.time=s.roundStart+.25;m:input(7,s.id,s.target);g.time=s.roundEnd;m:update(.1) end
 assert(g.money==0 and m.results[7].practice and m.results[7].reward==0)
end)
test('Server registration reuses sessions and caps custom validated rewards',function()
 local g,m=fixture();g.positions[7]={x=6,z=44};m:register('FutureRhythm',{Position={x=6,z=44},Cooldown=10,Duration=5,MaxReward=20,Rounds=1},{
  start=function(_,s) s.score=0 end,input=function(service,s,node) s.score+=node;if s.score>=3 then service:finish(s.owner,s,'Done') end;return true end,
  reward=function(_,s) return s.score*10 end,award=function(service,_,amount) service.g.money+=amount end,
  snapshot=function(_,_,public) public.prompt='Rhythm test' end,
 })
 assert(m:start(7,'FutureRhythm'));local id=m.sessions[7].id;assert(m:snapshot(7).active.prompt=='Rhythm test')
 assert(m:input(7,id,4));assert(g.money==20 and not m.sessions[7]);assert(not m:input(7,id,4))
end)
print('RESULT',count,'mini-game security/scoring tests passed')
