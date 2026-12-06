local Game=require(if script then script.Parent.GameService else "./GameService")
local Siege=require(if script then script.Parent.SiegeService else "./SiegeService")
local L={};L.__index=L
local function validLoadout(list) for _,u in ipairs(list) do if u.kind~="" then return true end end;return false end
local function member(room,owner) return room and (room.attacker==owner or room.defender==owner) end
function L.new(collections) return setmetatable({collections=collections,random=math.random,time=0,room=nil,active=nil,serial=0,results={}},L) end
function L:inMatch(owner) return self.active and self.active.members[owner] and not self.active.returned[owner] end
function L:busy(owner) return self:inMatch(owner) or member(self.room,owner) end
function L:create(defender,attacker,settings)
 if self.active then return false,"The battlefield is already in use" end
 self.serial+=1
 local overrides={Loadout=self.collections:freezeLoadout(defender),GenerateTerrain=true,PortalExpansion=true,MapSeed=self.random(1,2147483646)}
 if attacker then overrides.StartMoney=settings.budget=="Generous" and 3000 or 2000 end
 local Pool=require(if script then script.Parent.Parent.Parent.ReplicatedStorage.Shared.EntryPool else "../../ReplicatedStorage/Shared/EntryPool")
 local Grid=require(if script then script.Parent.GridService else "./GridService")
 local Config=require(if script then script.Parent.Parent.Parent.ReplicatedStorage.Shared.Config else "../../ReplicatedStorage/Shared/Config")
 local choices=Pool.candidates(Grid.new(Config),Config.MinSeparation)
 overrides.EntryChoice=choices[self.random(1,#choices)]
 local g=Game.new(defender,overrides)
 if attacker then g.siege=Siege.new(g,attacker,settings) end
 self.active={id=self.serial,game=g,defender=defender,attacker=attacker,members={[defender]=true},returned={},rewardedWave=0,mode=attacker and "Siege" or "Solo"}
 if attacker then self.active.members[attacker]=true end
 self.results[defender]=nil;if attacker then self.results[attacker]=nil end
 return true,"Match created"
end
function L:queue(owner,side)
 if not self.collections.profiles[owner] then return false,"Inventory is loading" end
 if self.active then return false,"The battlefield is in use. You can use the Loadout Hall while waiting." end
 if side=="Solo" then
  if self.room then return false,"The siege platform has reserved the battlefield. Leave or finish that queue first." end
  if not validLoadout(self.collections:freezeLoadout(owner)) then return false,"Equip at least one tower" end
  return self:create(owner)
 end
 if side~="Attacker" and side~="Defender" then return false,"Choose red or blue" end
 if not self.room then
  self.room={host=owner,status="Configuring",attacker=side=="Attacker" and owner or nil,defender=side=="Defender" and owner or nil,
   settings={budget="Standard",buildTime=60,duration=180},ready={},deadline=self.time+120}
  return true,"You host this siege. Confirm settings before anyone else can join."
 end
 local r=self.room
 if r.status=="Configuring" then return false,r.host==owner and "Confirm your siege settings" or "Host is choosing settings. Joining is locked." end
 if member(r,owner) then return false,"You are already in this queue" end
 local key=side=="Attacker" and "attacker" or "defender"
 if r[key] then return false,"That side is full (one player per side in this version)" end
 r[key]=owner;r.ready[owner]=false;return true,"Joined "..side..". Mark Ready when prepared."
end
function L:configure(owner,p)
 local r=self.room;if not r or r.host~=owner or r.status~="Configuring" then return false,"Only the first player can set these settings" end
 if not table.find({"Standard","Generous"},p.budget) or not table.find({30,60,90},p.buildTime) or not table.find({120,180,240},p.duration) then return false,"Choose the displayed siege presets" end
 r.settings={budget=p.budget,buildTime=p.buildTime,duration=p.duration};r.status="Open";r.ready={};r.deadline=self.time+300
 return true,"Settings confirmed. The other side can now join."
end
function L:ready(owner)
 local r=self.room;if not r or r.status~="Open" or not member(r,owner) then return false,"Join a configured siege first" end
 if owner==r.defender and not validLoadout(self.collections:freezeLoadout(owner)) then return false,"Equip a tower before defending" end
 r.ready[owner]=not r.ready[owner]
 if r.attacker and r.defender and r.ready[r.attacker] and r.ready[r.defender] then
  local ok,msg=self:create(r.defender,r.attacker,r.settings);if ok then self.room=nil end;return ok,msg
 end
 return true,r.ready[owner] and "Ready. Waiting for the other side." or "No longer ready"
end
function L:leaveQueue(owner)
 local r=self.room;if not member(r,owner) then return false,"You are not queued" end
 if r.attacker==owner then r.attacker=nil else r.defender=nil end;r.ready={}
 local remaining=r.attacker or r.defender
 if not remaining then self.room=nil
 elseif r.host==owner then r.host=remaining;r.status="Configuring";r.deadline=self.time+120 end
 return true,"Left siege queue"
end
function L:returnToLobby(owner)
 local m=self.active;if not self:inMatch(owner) then return false,"You are already in the lobby" end
 local g=m.game
 if g.phase~="Victory" and g.phase~="Defeat" then
  m.forfeit=true;g.phase=owner==m.defender and "Defeat" or "Victory";g.message=m.attacker and "Opponent left the match. The remaining side wins." or "Solo run ended. Return when ready.";g:clearMatchEffects()
 end
 m.returned[owner]=true
 local remaining=false;for id in pairs(m.members) do if not m.returned[id] then remaining=true end end
 if not remaining then self.active=nil end
 return true,"Returned to lobby"
end
function L:remove(owner)
 if self:inMatch(owner) then self:returnToLobby(owner) end
 if member(self.room,owner) then self:leaveQueue(owner) end
end
function L:update(dt)
 self.time+=dt
 if self.room and self.time>=self.room.deadline then self.room=nil end
 local m=self.active;if not m then return end
 local g=m.game
 if g.phase~="Victory" and g.phase~="Defeat" then g:update(dt) end
 if not g.siege then
  while m.rewardedWave<(g.completedWaves or 0) do m.rewardedWave+=1;self.collections:reward(m.defender,25,m.rewardedWave%3==0 and 1 or 0) end
 end
 if g.phase=="Victory" or g.phase=="Defeat" then
  if not m.endedAt then
   m.endedAt=self.time
   for owner in pairs(m.members) do
    if g.siege then local won=(owner==m.defender)==(g.phase=="Victory");self.results[owner]=(won and "Siege victory. " or "Siege defeat. ")..g.message
    else self.results[owner]=g.message end
   end
   if g.siege and not m.forfeit and g.siege.combatStarted and g.time-g.siege.combatStarted>=60 and g.siege.spent>=40 then
    local defenderWon=g.phase=="Victory"
    self.collections:reward(m.defender,defenderWon and 100 or 40,1);self.collections:reward(m.attacker,defenderWon and 40 or 100,1)
   end
  end
  if self.time-m.endedAt>=45 then self.active=nil end
 end
end
function L:snapshot(owner)
 local r=self.room;local room=nil
 if r then room={host=r.host,status=r.status,attacker=r.attacker,defender=r.defender,settings=table.clone(r.settings),ready=table.clone(r.ready),expires=math.max(0,r.deadline-self.time),member=member(r,owner)} end
 local m=self.active;local playing=self:inMatch(owner)
 return {screen=playing and "Match" or "Lobby",role=playing and (owner==m.defender and "Defender" or "Attacker") or "Lobby",mode=playing and m.mode or nil,
  matchID=playing and m.id or 0,room=room,arenaBusy=m~=nil,collection=self.collections:snapshot(owner),lastResult=self.results[owner],queued=member(r,owner)}
end
return L
