-- First PvP format: one attacker buys sends; one defender survives the agreed timer.
local S={};S.__index=S
local prices={Walker=10,Runner=15,Tank=40,Berserker=30,Healer=35}
function S.new(g,attacker,settings)
 return setmetatable({g=g,attacker=attacker,energy=60,cap=120,regen=5,prices=prices,spent=0,nextSend=0,
  duration=settings.duration,buildTime=settings.buildTime,buildUntil=g.realTime+settings.buildTime,combatStarted=nil},S)
end
function S:start()
 local g=self.g;if g.phase~="Preparation" then return false,"Siege already active" end
 g.phase="Combat";g.locked=true;g.wave=1;g.autoStart=false;g.autoAt=nil;g.speed=1;self.combatStarted=g.time
 g.message="Siege active: red sends enemies; blue protects the core.";return true
end
function S:send(owner,kind)
 local g=self.g
 if owner~=self.attacker then return false,"Only the red attacker can send enemies" end
 local cost=type(kind)=="string" and prices[kind]
 if not cost or g.phase~="Combat" then return false,"Choose an enemy during the siege" end
 if g.time<self.nextSend then return false,"Wait for the send cooldown" end
 if self.energy<cost then return false,"Not enough attack energy" end
 if g.enemies:count()>=g.config.MaxEnemies then return false,"Active enemy limit reached" end
 self.energy-=cost;self.spent+=cost;self.nextSend=g.time+.6;g.enemies:spawn(kind);return true,"Enemy sent"
end
function S:prepare() if self.g.phase=="Preparation" and self.g.realTime>=self.buildUntil then self:start() end end
function S:update(dt)
 if self.g.phase~="Combat" then return end
 self.energy=math.min(self.cap,self.energy+self.regen*dt)
 if self.g.time-self.combatStarted>=self.duration then self.g.phase="Victory";self.g.message="Blue held the core. Defenders win!" end
end
function S:snapshot()
 return {attackerID=self.attacker,energy=math.floor(self.energy),energyCap=self.cap,regen=self.regen,prices=table.clone(prices),
  buildRemaining=math.max(0,self.buildUntil-self.g.realTime),remaining=self.combatStarted and math.max(0,self.duration-(self.g.time-self.combatStarted)) or self.duration}
end
return S
