local W={};W.__index=W
function W.new(g) return setmetatable({g=g,queue={},cursor=1,timer=0},W) end
function W:start()
 local g=self.g;if g.phase~="Preparation" then return false,"A wave is already active" end
 if not g.grid:reachable() then return false,"No route to the core" end
 if g.wave>=#g.waves then return false,"All waves complete" end
 g.autoAt=nil;self.queue={};self.cursor=1;self.timer=0;g.wave+=1;g.phase="Combat";g.locked=true
 -- Interleave groups so support and frontliners arrive together.
 local groups={};for _,group in ipairs(g.waves[g.wave]) do table.insert(groups,{kind=group[1],count=group[2],scale=group[3] or 1}) end
 local active=true;while active do active=false;for _,group in ipairs(groups) do if group.count>0 then table.insert(self.queue,{group.kind,group.scale});group.count-=1;active=true end end end
 return true
end
function W:remaining() return math.max(0,#self.queue-self.cursor+1)+self.g.enemies:count() end
function W:update(dt)
 if self.g.siege then self.g.siege:update(dt);return end
 local g=self.g;self.timer-=dt
 if self.timer<=0 and self.cursor<=#self.queue and g.enemies:count()<g.config.MaxEnemies then
  local e=self.queue[self.cursor];self.cursor+=1;g.enemies:spawn(e[1],e[2]);self.timer=g.config.SpawnInterval
 end
 if self.cursor>#self.queue and g.enemies:count()==0 then
  g.completedWaves=(g.completedWaves or 0)+1
  g.minigames:waveComplete(g.ownerID)
  g.money+=g.config.WaveReward+g.wave*15
  for _,t in pairs(g.grid.towers) do if t.kind=="Banker" then g.money+=t.stats.WaveBonus;if g.milestones and g.milestones.has(t,"interest") then g.money+=math.min(100,math.floor(g.money*.03)) end end end
  g.summons.units={};g.phase=if g.wave>=#g.waves then "Victory" else "Preparation"
  g.message=if g.phase=="Victory" then "The bastion stands. All 20 waves defeated!" else "Wave cleared. Rebuild, repair, and choose your next upgrades."
 end
end
return W
