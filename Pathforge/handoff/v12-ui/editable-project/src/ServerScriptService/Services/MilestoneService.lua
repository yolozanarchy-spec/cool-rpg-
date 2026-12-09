local Definitions=require(if script then script.Parent.Parent.Parent.ReplicatedStorage.Shared.MilestoneDefinitions else "../../ReplicatedStorage/Shared/MilestoneDefinitions")
local Mutations=require(if script then script.Parent.MutationService else "./MutationService")
local M={};M.definitions=Definitions
function M.has(t,id) return t.perks and t.perks[id]==true end
function M.refresh(t,config)
 t.perks=t.perks or {};t.perkChoices=t.perkChoices or {};t.milestonesClaimed=t.milestonesClaimed or 0
 local interval=config.MilestoneInterval or 10
 t.pendingMilestones=math.max(0,math.floor(t.level/interval)-t.milestonesClaimed)
 if t.pendingMilestones==0 or #t.perkChoices>0 then return end
 local bag={}
 for _,d in ipairs(Definitions) do
  if not t.perks[d.id] and (not d.kinds or table.find(d.kinds,t.kind)) and (not d.exclude or not table.find(d.exclude,t.kind)) then table.insert(bag,d.id) end
 end
 for _=1,math.min((config.MilestoneOfferCount or 3)+Mutations.offers(t.mutation),#bag) do table.insert(t.perkChoices,table.remove(bag,math.random(#bag))) end
end
function M.apply(t,s)
 local function mul(field,n) if s[field] then s[field]*=n end end
 if M.has(t,"longwatch") then mul("Range",2) end
 if M.has(t,"rapid") then mul("AttackSpeed",1.25) end
 if M.has(t,"armor") then mul("Health",1.5);s.Armour=(s.Armour or 0)+5 end
 if M.has(t,"regen") then s.Regen=(s.Regen or 0)+3 end
 if M.has(t,"income") then mul("Income",1.5) end
 if M.has(t,"dividend") then s.WaveBonus=(s.WaveBonus or 0)+100 end
 if M.has(t,"swarm") then s.SummonLimit+=2 end
 if M.has(t,"elite") then mul("SummonHealth",1.75);mul("SummonDamage",1.5) end
 if M.has(t,"quickSummon") then s.SummonInterval=math.max(1,s.SummonInterval*.65);mul("SummonSpeed",1.25) end
 if M.has(t,"masterRepair") then mul("Repair",1.75) end
 if M.has(t,"areaRepair") then s.RepairTargets+=2 end
 if s.Damage then s.Damage+=(t.killDamage or 0) end
 return s
end
function M.choose(g,t,id)
 M.refresh(t,g.config)
 if type(id)~="string" or not table.find(t.perkChoices,id) or t.pendingMilestones<=0 or t.perks[id] then return false,"Choose one of this tower's offered upgrades" end
 local old=t.stats.Health;local oldSummonHealth=t.stats.SummonHealth
 t.perks[id]=true;t.milestonesClaimed+=1;t.perkChoices={};t.stats=g.upgrade.stats(t,g.towerDefs,g.statDefs)
 if id=="elite" and oldSummonHealth then
  for _,unit in pairs(g.summons.units) do if unit.ownerID==t.id and unit.hp>0 then
   local maximum=t.stats.SummonHealth*(unit.healthScale or 1)
   local increase=math.max(0,maximum-unit.maxHP);unit.maxHP=maximum;unit.hp=math.min(unit.maxHP,unit.hp+increase)
  end end
 end
 t.hp=math.min(t.stats.Health,t.hp+math.max(0,t.stats.Health-old));M.refresh(t,g.config);g.grid:touch()
 g:effect(t.x,t.z,t.x,t.z,"LevelUp");return true,"Milestone upgrade chosen"
end
function M.kill(g,t)
 if M.has(t,"harvest") then t.killDamage=(t.killDamage or 0)+.1;t.stats=g.upgrade.stats(t,g.towerDefs,g.statDefs) end
 if M.has(t,"bounty") then g.money+=2 end
 if M.has(t,"soulRepair") then t.hp=math.min(t.stats.Health,t.hp+10) end
end
return M
