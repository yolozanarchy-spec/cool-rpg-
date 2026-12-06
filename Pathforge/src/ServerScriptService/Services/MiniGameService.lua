-- One reusable server-owned session framework for defender activities (and future roles).
-- No client score, elapsed time, reward amount or completion message is accepted.
local M={};M.__index=M
local defaults={
 Blacksmith={Cooldown=60,Duration=14,Position={x=6,z=44},Rounds=5,RoundDuration=2.3,Period=1.8,BuffDuration=20},
 Mining={Cooldown=60,Duration=12,Position={x=20,z=44},Rounds=10,RoundDuration=1,TargetWindow=.85,RewardPerPoint=10,MaxReward=100},
 CoreCharging={Cooldown=90,Duration=22,Position={x=34,z=44},Rounds=3,PlaybackInterval=.45,ShieldPerRound=5,MaxShield=15,ShieldDuration=30},
}
local function validNumber(n) return type(n)=="number" and n==n and math.abs(n)<1e12 end
function M:clock() return self.g.realTime or self.g.time end
function M.new(g) return setmetatable({g=g,sessions={},cooldowns={},results={},registry=table.clone(defaults),handlers={}},M) end
-- Server-only extension hook. New attacker activities reuse session/range/cooldown validation.
-- Handlers must derive scores from validated inputs; reward() returns an amount, award() applies it.
function M:register(kind,settings,handler)
 assert(type(kind)=="string" and #kind<=32 and not self.registry[kind],"Mini-game registration must use a new name")
 assert(type(settings)=="table" and type(settings.Position)=="table" and type(settings.Cooldown)=="number" and settings.Cooldown>=0 and type(settings.Duration)=="number" and settings.Duration>0 and type(settings.MaxReward)=="number" and settings.MaxReward>=0,"Invalid mini-game registration settings")
 for _,name in ipairs({"start","input","reward","award","snapshot"}) do assert(type(handler[name])=="function","Mini-game handler missing "..name) end
 self.registry[kind]=table.clone(settings);self.handlers[kind]=handler
end
function M:settings(kind)
 local out=table.clone(self.registry[kind]);for k,v in pairs((self.g.config.MiniGames or {})[kind] or {}) do out[k]=v end
 out.Position=(self.g.config.Stations or {})[kind] or out.Position;return out
end
function M:inRange(owner,kind)
 local p=(self.g.positions or {})[owner];if not p or not validNumber(p.x) or not validNumber(p.z) then return false end
 local station=self:settings(kind).Position;local radius=(self.g.config.StationRange or self.g.config.InteractionRange or 20)/self.g.config.CellSize
 return (p.x-station.x)^2+(p.z-station.z)^2<=radius*radius
end
function M:randomNode()
 return math.clamp(math.floor(self.g.random()*4)+1,1,4)
end
function M:setupRound(s)
 local now=self:clock();local cfg=s.settings;s.attempted=false;s.outcome=nil
 if self.handlers[s.kind] then self.handlers[s.kind].start(self,s);return end
 if s.kind=="Blacksmith" then
  s.roundStart=s.startTime+(s.round-1)*cfg.RoundDuration;s.roundEnd=s.roundStart+cfg.RoundDuration
  s.targetCenter=.35+self.g.random()*.30;s.zoneWidth=math.max(.12,.32-(s.round-1)*.045)
 elseif s.kind=="Mining" then
  s.roundStart=s.startTime+(s.round-1)*cfg.RoundDuration;s.roundEnd=s.roundStart+cfg.RoundDuration
  s.targetUntil=s.roundStart+cfg.TargetWindow;s.target=self:randomNode()
 else
  local length=s.round+1;s.sequence={};for _=1,length do table.insert(s.sequence,self:randomNode()) end
  s.roundStart=now;s.displayUntil=now+length*cfg.PlaybackInterval+.35
  s.inputIndex=1;s.inputDeadline=s.displayUntil+3+length*.45
 end
end
function M:start(owner,kind,practice)
 local g=self.g
 if owner~=g.ownerID then return false,"Only the active defender can use stations" end
 if type(kind)~="string" or not self.registry[kind] then return false,"Unknown mini-game station" end
 if self.sessions[owner] then return false,"Finish or cancel your current mini-game first" end
 local practicing=practice==true and g.config.PracticeMiniGames==true
 if g.phase~="Combat" and not (practicing and g.phase=="Preparation") then return false,"Reward mini-games are available during combat" end
 if not self:inRange(owner,kind) then return false,"Approach the station first" end
 local cds=self.cooldowns[owner] or {};self.cooldowns[owner]=cds
 if (cds[kind] or 0)>self:clock() then return false,"This station is cooling down" end
 local cfg=self:settings(kind)
 local s={id=g:nextID(),kind=kind,owner=owner,role="Defender",startTime=self:clock(),deadline=self:clock()+cfg.Duration,
  settings=cfg,round=1,score=0,lastInput=-math.huge,practice=practicing}
 self.sessions[owner]=s;cds[kind]=self:clock()+cfg.Cooldown;self.results[owner]=nil;self:setupRound(s)
 return true,"Mini-game started"
end
function M:finish(owner,s,reason)
 if self.sessions[owner]~=s then return end
 local g=self.g;local cfg=s.settings;local reward=0
 if not s.practice and g.phase=="Combat" then
  if self.handlers[s.kind] then
   local handler=self.handlers[s.kind];reward=math.clamp(handler.reward(self,s) or 0,0,cfg.MaxReward);handler.award(self,s,reward)
  elseif s.kind=="Blacksmith" then
   reward=math.min(.25,s.score*.05)
   if reward>0 then g.buffs:add({id="Blacksmith",source="Blacksmith",target="AllTowers",stat="Damage",magnitude=reward,duration=cfg.BuffDuration,stacking="Replace"}) end
  elseif s.kind=="Mining" then reward=math.clamp(s.score*cfg.RewardPerPoint,0,cfg.MaxReward);g.money+=reward
  else reward=math.clamp(s.score*cfg.ShieldPerRound,0,cfg.MaxShield);if reward>0 then g.buffs:shield(reward,cfg.ShieldDuration,"CoreCharging") end end
 end
 local display=if self.handlers[s.kind] then tostring(reward).." "..(cfg.RewardLabel or "resources") else s.kind=="Blacksmith" and (math.floor(reward*100+.5).."% damage") or s.kind=="Mining" and ("$"..reward) or (reward.." core shield")
 self.results[owner]={kind=s.kind,score=s.score,reward=reward,practice=s.practice,
  message=(s.practice and "Practice complete — no reward. " or "Station complete: "..display..". ")..(reason or ""),finishedAt=self:clock()}
 local at=cfg.Position;if g.effect and at then g:effect(at.x,at.z,at.x,at.z,reward>0 and "StationComplete" or "StationFail") end
 self.sessions[owner]=nil
end
function M:waveComplete(owner)
 local s=self.sessions[owner]
 if s and self:catchUp(owner,s) then self:finish(owner,s,"Wave cleared: only completed, server-validated progress was rewarded.") end
end
function M:cancel(owner,reason)
 local s=self.sessions[owner];if not s then return false,"No active mini-game" end
 self.sessions[owner]=nil
 self.results[owner]={kind=s.kind,score=s.score,reward=0,message=reason or "Mini-game cancelled. No reward.",finishedAt=self:clock()}
 return true,"Mini-game cancelled"
end
function M:advance(owner,s)
 s.round+=1
 if s.round>s.settings.Rounds then self:finish(owner,s,"Good work, defender.");return end
 self:setupRound(s)
end
function M:catchUp(owner,s)
 local g=self.g
 if not self:inRange(owner,s.kind) then self:cancel(owner,"You left the station. No reward.");return false end
 if g.phase~="Combat" and not (s.practice and g.phase=="Preparation") then self:cancel(owner,"The combat phase ended. No reward.");return false end
 if self:clock()>=s.deadline then self:cancel(owner,"Time expired. No reward.");return false end
 if self.handlers[s.kind] then
  local handler=self.handlers[s.kind];if handler.update then handler.update(self,s) end
 elseif s.kind=="Blacksmith" or s.kind=="Mining" then
  while self.sessions[owner]==s and self:clock()>=s.roundEnd do self:advance(owner,s) end
 elseif self:clock()>s.inputDeadline then self:finish(owner,s,"Sequence timed out.") end
 return self.sessions[owner]==s
end
function M:input(owner,id,node)
 local s=self.sessions[owner]
 if owner~=self.g.ownerID or not s or not validNumber(id) or s.id~=id then return false,"Invalid or expired mini-game session" end
 if not validNumber(node) or node%1~=0 then return false,"Invalid mini-game input" end
 if not self:catchUp(owner,s) then return false,"Session ended" end
 local now=self:clock()
 if now-s.lastInput<.12 then return false,"Inputs are too close together" end
 if self.handlers[s.kind] then s.lastInput=now;return self.handlers[s.kind].input(self,s,node)
 elseif s.kind=="Blacksmith" then
  if node~=0 or s.attempted or now<s.roundStart then return false,"Wait for the next strike" end
  s.lastInput=now;s.attempted=true
  local phase=((now-s.roundStart)/s.settings.Period)%1
  local indicator=phase<.5 and phase*2 or (1-phase)*2
  -- A small fixed tolerance absorbs scheduling jitter, never a client-supplied timestamp.
  local tolerance=.035
  s.outcome=math.abs(indicator-s.targetCenter)<=s.zoneWidth*.5+tolerance
  if s.outcome then s.score+=1 end
  return true,s.outcome and "Perfect strike" or "Missed the target zone"
 elseif s.kind=="Mining" then
  if node<1 or node>4 or s.attempted then return false,"Choose one node per round" end
  s.lastInput=now;s.attempted=true;s.outcome=now<=s.targetUntil and node==s.target
  if s.outcome then s.score+=1 else s.score=math.max(0,s.score-1) end
  return true,s.outcome and "Ore collected" or "Wrong or late node"
 else
  if node<1 or node>4 then return false,"Unknown energy node" end
  if now<s.displayUntil then return false,"Watch the sequence first" end
  s.lastInput=now
  if node~=s.sequence[s.inputIndex] then self:finish(owner,s,"The sequence broke.");return true,"Sequence failed" end
  s.inputIndex+=1
  if s.inputIndex>#s.sequence then s.score+=1;self:advance(owner,s) end
  return true,"Energy node accepted"
 end
end
function M:update(_dt)
 local owners={};for owner in pairs(self.sessions) do table.insert(owners,owner) end
 for _,owner in ipairs(owners) do local s=self.sessions[owner];if s then self:catchUp(owner,s) end end
end
function M:snapshot(owner)
 local g=self.g;local cds={}
 for kind in pairs(self.registry) do cds[kind]=math.max(0,((self.cooldowns[owner] or {})[kind] or 0)-self:clock()) end
 local s=self.sessions[owner];local active=nil
 if s then
  active={kind=s.kind,id=s.id,role=s.role,practice=s.practice,serverTime=self:clock(),startTime=s.startTime,deadline=s.deadline,
   step=s.round,round=s.round,score=s.score,rounds=s.settings.Rounds,attempted=s.attempted,outcome=s.outcome,
   roundStart=s.roundStart,roundEnd=s.roundEnd}
  if self.handlers[s.kind] then self.handlers[s.kind].snapshot(self,s,active)
  elseif s.kind=="Blacksmith" then active.strikeStarted=s.roundStart;active.period=s.settings.Period;active.targetCenter=s.targetCenter;active.zoneWidth=s.zoneWidth;active.struck=s.attempted
  elseif s.kind=="Mining" then active.target=s.target;active.targetUntil=s.targetUntil
  else
   active.displayUntil=s.displayUntil;active.playbackInterval=s.settings.PlaybackInterval;active.inputIndex=s.inputIndex;active.inputDeadline=s.inputDeadline
   if self:clock()<s.displayUntil then active.sequence=table.clone(s.sequence) end
  end
 end
 local result=self.results[owner]
 return {active=active,cooldowns=cds,lastResult=result and table.clone(result) or nil,serverTime=self:clock()}
end
return M
