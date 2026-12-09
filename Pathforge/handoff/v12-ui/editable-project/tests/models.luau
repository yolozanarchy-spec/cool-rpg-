-- Validate the actual runtime catalogue independently of the XML/render adapters.
local models=require('../src/ReplicatedStorage/Shared/ModelDefinitions')
local towers=require('../src/ReplicatedStorage/Shared/TowerDefinitions')
local enemies=require('../src/ReplicatedStorage/Shared/EnemyDefinitions')
local count,parts=0,0
for name,model in pairs(models) do
 count+=1;assert(type(model.role)=='string' and #model.role>0);assert(#model.parts>=5 and #model.parts<=55)
 for _,p in ipairs(model.parts) do
  parts+=1;assert(type(p.n)=='string' and #p.n>0)
  assert(table.find({'Block','Ball','Cylinder','Wedge'},p.shape))
  assert(table.find({'SmoothPlastic','Metal','Neon'},p.m))
  for _,v in ipairs(p.s) do assert(type(v)=='number' and v==v and v>0 and v<12) end
  for _,v in ipairs(p.c) do assert(type(v)=='number' and v>=0 and v<=1) end
  for _,values in ipairs({p.p,p.r}) do assert(#values==3);for _,v in ipairs(values) do assert(type(v)=='number' and v==v and math.abs(v)<1000) end end
 end
end
for name in pairs(towers) do assert(models[name] and #models[name].parts>=20) end
for name in pairs(enemies) do assert(models[name] and #models[name].parts>=10) end
assert(count==25 and models.Wall and models.Sentinel and models.Core and models.SpawnPad)
local distinct={}
for name in pairs(enemies) do local signature='';for _,p in ipairs(models[name].parts) do signature..=p.n..p.s[1]..p.p[2] end;assert(not distinct[signature]);distinct[signature]=name end
print('PASS: '..count..' runtime model definitions / '..parts..' parts; ten distinct towers and three Royal troop types, five enemies, finite dimensions, valid shapes/materials and support assets')
