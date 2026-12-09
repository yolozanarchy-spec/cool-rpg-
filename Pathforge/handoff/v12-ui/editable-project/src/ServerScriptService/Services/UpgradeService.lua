local M=require(if script then script.Parent.MilestoneService else "./MilestoneService")
local Mutations=require(if script then script.Parent.MutationService else "./MutationService")
local U={}
function U.stats(t,defs,statDefs)
 local out=table.clone(defs[t.kind])
 for name,count in pairs(t.upgrades) do
  local d=statDefs[name];local base=out[name] or 0
  out[name]=math.max(d.Min or 0,base*(1+(d.Step or 0)*count)+(d.Add or 0)*count)
 end
 Mutations.apply(t,out);M.apply(t,out)
 if t.wall then out.Range*=.5 end
 return out
end
function U.xp(t,amount,config)
 if amount<=0 then return end
 amount*=Mutations.xp(t.mutation)
 if M.has(t,"mentor") then amount*=1.5 end
 t.xp+=amount
 while t.xp>=t.nextXP do t.xp-=t.nextXP;t.level+=1;t.points+=1;t.nextXP=math.floor(t.nextXP*1.25+.5) end
 t.milestone=math.floor(t.level/(config.MilestoneInterval or 10));M.refresh(t,config)
end
function U.allowed(kind,defs)
 local out={};for k in pairs(defs[kind]) do if k~="Cost" and k~="Color" and k~="Role" then table.insert(out,k) end end;table.sort(out);return out
end
function U.spend(t,name,defs,statDefs)
 local d=statDefs[name];if not d or defs[t.kind][name]==nil or t.points<1 then return false,"No point or unsupported stat" end
 local count=t.upgrades[name] or 0;if count>=(d.Cap or 20) then return false,"Stat limit reached" end
 local old=t.stats.Health;t.points-=1;t.upgrades[name]=count+1;t.stats=U.stats(t,defs,statDefs)
 if name=="Health" then t.hp+=t.stats.Health-old end
 return true
end
return U
