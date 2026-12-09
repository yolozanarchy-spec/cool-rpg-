local D=require(if script then script.Parent.Parent.Parent.ReplicatedStorage.Shared.MutationDefinitions else "../../ReplicatedStorage/Shared/MutationDefinitions")
local M={definitions=D}
function M.compatible(kind,id,defs)
 if id==nil or id=="" then return true end
 local d=D[id];local base=defs[kind]
 return d~=nil and base~=nil and (not d.combatOnly or base.Damage~=nil or base.SummonDamage~=nil)
end
function M.cost(kind,id,defs) return math.ceil(defs[kind].Cost*((D[id] or {}).cost or 1)) end
function M.xp(id) return (D[id] or {}).xp or 1 end
function M.offers(id) return (D[id] or {}).offers or 0 end
function M.apply(t,s)
 local d=D[t.mutation];if not d then return s end
 local function mul(key,n) if s[key] then s[key]*=n end end
 for _,key in ipairs({"Damage","SummonDamage","BurnDamage"}) do mul(key,d.damage or 1) end
 mul("Range",d.range or 1);mul("Health",d.health or 1)
 mul("AttackSpeed",d.attackSpeed or 1);mul("SummonAttackSpeed",d.attackSpeed or 1)
 if d.efficient then
  for _,key in ipairs({"Health","Damage","AttackSpeed","Range","Armour","Regen","CritChance","CritDamage","Penetration","Cleave","Knockback","SummonHealth","SummonDamage","SummonSpeed","SummonAttackSpeed","Income","WaveBonus","XPGeneration","Repair","Efficiency","BurnDamage","BurnDuration","SplashRadius","ChainRange","FreezeDuration"}) do mul(key,.8) end
  for _,key in ipairs({"SummonLimit","RepairTargets","ChainTargets"}) do if s[key] then s[key]=math.max(1,math.floor(s[key]*.8)) end end
  if s.SummonInterval then s.SummonInterval/=.8 end
 end
 s.Cost=M.cost(t.kind,t.mutation,{[t.kind]=s});return s
end
return M
