local Motion=require('../src/ReplicatedStorage/Shared/CharacterMotion')
local Models=require('../src/ReplicatedStorage/Shared/ModelDefinitions')
local function json(value)
 if type(value)=='string' then return '"'..value:gsub('"','\\"')..'"' end
 if type(value)=='number' then return string.format('%.7f',value) end
 local rows={}
 if #value>0 then for _,v in ipairs(value) do table.insert(rows,json(v)) end;return '['..table.concat(rows,',')..']' end
 for k,v in pairs(value) do table.insert(rows,json(k)..':'..json(v)) end;return '{'..table.concat(rows,',')..'}'
end
local samples={}
for _,entry in ipairs({{'Brawler','Idle',.1},{'Brawler','Punch',.3},{'Sniper','Shoot_OneHanded',.2},{'Engineer','PickUp',.55},{'Walker','Walk',.3},{'Runner','Run',.3},{'RoyalSwordsman','SwordSlash',.5},{'RoyalArcher','Shoot_OneHanded',.2}}) do
 local kind,clip,time=table.unpack(entry);local groups={};local pose=Motion.sample(clip,time,true);local parts={}
 for _,group in ipairs(Motion.channels) do groups[group]={rotation=pose[group],pivot={Motion.pivot(group,1)}} end
 for _,part in ipairs(Models[kind].parts) do local d=table.clone(part);d.group=Motion.group(d.n,d.p[1],d.p[2]);table.insert(parts,d) end
 table.insert(samples,{kind=kind,clip=clip,time=time,bob=pose.bob,groups=groups,parts=parts})
end
print(json({samples=samples}))
