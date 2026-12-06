-- A solo run stays in Combat after its first start. Overlapping waves retain
-- separate pending/live counts so skipping never clears enemies or pays rewards.
local W={};W.__index=W
function W.new(g) return setmetatable({g=g,queue={},cursor=1,timer=0,records={},totalLaunched=0,nextWaveAt=nil},W) end
function W:spawning() return self.cursor<=#self.queue end
function W:canSendNext()
 local g=self.g
 return not g.siege and (g.phase=="Preparation" or g.phase=="Combat") and g.wave<#g.waves and not self:spawning()
end
function W:start()
 local g=self.g
 if g.phase~="Preparation" and g.phase~="Combat" then return false,"The run has ended" end
 if g.wave>=#g.waves then return false,"All waves have been sent" end
 if self:spawning() then return false,"Wait until this wave finishes spawning" end
 if not g.grid:reachable() then return false,"No route to the core" end
 self.queue={};self.cursor=1;self.timer=0;self.nextWaveAt=nil;g.wave+=1;g.phase="Combat";g.locked=true
 local groups={};for _,group in ipairs(g.waves[g.wave]) do table.insert(groups,{kind=group[1],count=group[2],scale=group[3] or 1}) end
 local active=true;while active do active=false;for _,group in ipairs(groups) do if group.count>0 then table.insert(self.queue,{group.kind,group.scale});group.count-=1;active=true end end end
 self.records[g.wave]={number=g.wave,total=#self.queue,pending=#self.queue,cleared=false}
 self.totalLaunched+=#self.queue;g.message="Wave "..g.wave.." incoming. Keep building and defending."
 return true,"Wave "..g.wave.." sent"
end
function W:remaining() return math.max(0,#self.queue-self.cursor+1)+self.g.enemies:count() end
function W:liveCounts()
 local counts={}
 for _,e in pairs(self.g.enemies.units) do if e.hp>0 and e.waveID then counts[e.waveID]=(counts[e.waveID] or 0)+1 end end
 return counts
end
function W:reward(record)
 local g=self.g;record.cleared=true;g.completedWaves+=1
 g.money+=g.config.WaveReward+record.number*15
 for _,t in pairs(g.grid.towers) do if t.kind=="Banker" then
  g.money+=t.stats.WaveBonus
  if g.milestones and g.milestones.has(t,"interest") then g.money+=math.min(100,math.floor(g.money*.03)) end
 end end
 g:effect(g.grid.goal.x,g.grid.goal.z,g.grid.goal.x,g.grid.goal.z,"WaveComplete")
 g.message="Wave "..record.number.." cleared. Defense continues."
end
function W:update(dt)
 if self.g.siege then self.g.siege:update(dt);return end
 local g=self.g;if g.wave==0 or g.phase~="Combat" then return end
 self.timer-=dt
 if self.timer<=0 and self:spawning() and g.enemies:count()<g.config.MaxEnemies then
  local e=self.queue[self.cursor];self.cursor+=1;g.enemies:spawn(e[1],e[2],g.wave);self.timer=g.config.SpawnInterval
  self.records[g.wave].pending-=1
 end
 local live=self:liveCounts()
 for _,record in ipairs(self.records) do
  if not record.cleared and record.pending==0 and (live[record.number] or 0)==0 then self:reward(record) end
 end
 if g.wave==#g.waves and g.completedWaves==#g.waves and self:remaining()==0 then
  -- Intermediate clears do not interrupt station sessions or friendly units.
  g.minigames:waveComplete(g.ownerID);g.summons.units={};g.phase="Victory";self.nextWaveAt=nil
  g.message="The bastion stands. All "..#g.waves.." waves defeated!";return
 end
 if self:canSendNext() then
  if self:remaining()==0 then self:start()
  elseif g.autoSkip then
   self.nextWaveAt=self.nextWaveAt or g.time+g.config.AutoSkipDelay
   if g.time+.000001>=self.nextWaveAt then self:start() end
  else self.nextWaveAt=nil end
 end
end
function W:snapshot()
 local active={};local live=self:liveCounts()
 for _,r in ipairs(self.records) do if not r.cleared then table.insert(active,{number=r.number,pending=r.pending,alive=live[r.number] or 0,total=r.total}) end end
 local nextIn=nil
 if self.g.autoSkip and self.g.phase=="Combat" and self:canSendNext() and self.nextWaveAt then nextIn=math.max(0,self.nextWaveAt-self.g.time) end
 return active,nextIn
end
return W
