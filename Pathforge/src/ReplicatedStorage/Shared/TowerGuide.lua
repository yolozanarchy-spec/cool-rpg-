local Towers=require(if script then script.Parent.TowerDefinitions else "./TowerDefinitions")
local Royal=require(if script then script.Parent.RoyalUnitDefinitions else "./RoyalUnitDefinitions")
local G={}
G.descriptions={
 Brawler="A durable close-range defender that punches nearby enemies. Ground Brawlers can absorb attacks; wall-mounted Brawlers trade half their range for protection.",
 Sniper="A long-range precision weapon. Its own critical-hit and penetration upgrades help defeat tough enemies and enemies lined up behind its target.",
 Summoner="Creates sentinels beside the tower. They defend its local area, fight nearby enemies and have their own health. Their damage earns XP for this Summoner.",
 Banker="Produces match gold continuously during combat and can earn wave-clear dividends. It does not attack. Income gives this Banker its own contribution XP.",
 Engineer="Repairs nearby injured towers, prioritizing the lowest health fraction. Useful repairs earn XP; it does not attack or earn XP by healing healthy towers.",
 Pyromancer="Splashes fire around its target and applies lingering burns. Repeated hits refresh this tower's burn instead of stacking unlimited copies of it.",
 Cryomancer="Chills enemies to slow them. Three chilling hits briefly freeze an enemy; a short immunity window prevents permanent repeated freezing.",
 Tesla="Lightning jumps between distinct nearby enemies, dealing less damage on later jumps. Range and chain upgrades help reach clustered groups.",
 Artillery="Deals heavy area damage with explosive shells. It cannot select enemies inside its minimum firing range, so protect its dead zone.",
 King="Cycles Guards, Swordsmen and ranged Archers from your Core (heart). Troops march around walls, have their own health and earn XP for King. Range governs troop reach, not King's location. Losing King dismisses its troops.",
}
local order={"Cost","Health","Damage","AttackSpeed","Range","MinRange","Armour","Regen","CritChance","CritDamage","Penetration","Cleave","Knockback","SummonInterval","SummonLimit","SummonHealth","SummonDamage","SummonSpeed","SummonAttackSpeed","Income","WaveBonus","XPGeneration","Repair","RepairTargets","Efficiency","BurnDamage","BurnDuration","SplashRadius","FreezeDuration","ChainTargets","ChainRange"}
local names={Cost="Placement cost",Health="Maximum health",AttackSpeed="Attack speed",Range="Range",MinRange="Minimum range",Armour="Armour",Regen="Regeneration",CritChance="Critical chance",CritDamage="Critical damage",SummonInterval="Summon interval",SummonLimit="Living summon limit",SummonHealth="Base summon health",SummonDamage="Base summon damage",SummonSpeed="Base summon speed",SummonAttackSpeed="Base summon attack speed",WaveBonus="Wave-clear bonus",XPGeneration="Income XP bonus",RepairTargets="Repair targets",BurnDamage="Burn damage",BurnDuration="Burn duration",SplashRadius="Splash radius",FreezeDuration="Freeze duration",ChainTargets="Chain targets",ChainRange="Chain jump range"}
local suffix={Cost=" gold",Health=" HP",Damage=" / hit",AttackSpeed=" / game sec",Range=" studs",MinRange=" studs",Regen=" HP / game sec",SummonInterval=" game sec",SummonHealth=" HP",SummonDamage=" / hit",SummonSpeed=" studs / game sec",SummonAttackSpeed=" / game sec",Income=" gold / game sec",WaveBonus=" gold",Repair=" HP / game sec",BurnDamage=" HP / game sec",BurnDuration=" game sec",SplashRadius=" studs",FreezeDuration=" game sec",ChainRange=" studs"}
function G.number(value) return (string.format("%.2f",value):gsub("0+$",""):gsub("%.$","")) end
function G.entries(kind)
 local d=Towers[kind];if not d then return {} end
 local keys={};local seen={}
 for _,key in ipairs(order) do if type(d[key])=="number" then table.insert(keys,key);seen[key]=true end end
 local extra={};for key,value in pairs(d) do if type(value)=="number" and not seen[key] then table.insert(extra,key) end end;table.sort(extra)
 for _,key in ipairs(extra) do table.insert(keys,key) end
 local out={};for _,key in ipairs(keys) do local value=d[key];local formatted=G.number(value)..(suffix[key] or "")
  if key=="CritChance" or key=="Efficiency" or key=="XPGeneration" then formatted=G.number(value*100).."%"
  elseif key=="CritDamage" then formatted=G.number(value).."x" end
  table.insert(out,{key=key,name=kind=="King" and key=="Range" and "Troop detection range" or names[key] or key,value=value,text=formatted})
 end;return out
end
function G.roster(kind)
 if kind~="King" then return {} end
 local d=Towers.King;local list={}
 for _,id in ipairs(Royal.Order) do local u=Royal.Types[id]
  table.insert(list,{id=id,name=u.Name,health=d.SummonHealth*u.Health,damage=d.SummonDamage*u.Damage,speed=d.SummonSpeed*u.Speed,attackSpeed=d.SummonAttackSpeed*u.AttackSpeed,range=d.Range*u.Range,armour=u.Armour})
 end;return list
end
return G
