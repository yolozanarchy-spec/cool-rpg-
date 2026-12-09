local Motion=require('../src/ReplicatedStorage/Shared/CharacterMotion')
local Models=require('../src/ReplicatedStorage/Shared/ModelDefinitions')
local count=0
for name,clip in pairs(Motion.clips) do
 count+=1;assert(clip.duration>0 and #clip.frames>=2)
 for _,frame in ipairs(clip.frames) do
  assert(#frame==25 and math.abs(frame[1])<=.100001)
  for at=2,22,4 do
   local norm=0;for i=at,at+3 do local value=frame[i];assert(value==value and math.abs(value)<=1.00001);norm+=value*value end
   assert(math.abs(norm-1)<.00001,name..' contains an invalid quaternion')
  end
 end
 for _,time in ipairs({0,clip.duration*.11,clip.duration*.53,clip.duration,clip.duration*21.33}) do
  local pose=Motion.sample(name,time,true)
  for _,group in ipairs(Motion.channels) do
   local q=pose[group];local norm=0;for _,value in ipairs(q) do norm+=value*value end
   assert(math.abs(norm-1)<.00001,'Sampler did not preserve unit quaternions')
  end
 end
end
assert(count==17)
assert(Motion.mode('Brawler',false,false)=='Idle')
assert(Motion.mode('Walker',true,false)=='Walk' and Motion.mode('Runner',true,false)=='Run')
assert(Motion.mode('RoyalSwordsman',true,true)=='SwordSlash')
assert(Motion.mode('Sniper',false,true)=='Shoot_OneHanded' and Motion.mode('Engineer',false,true)=='PickUp')
for group,q in pairs(Motion.sample('Idle',0,false)) do if group~='bob' then assert(math.abs(q[4]-1)<.00001) end end
for group,q in pairs(Motion.sample('Shoot_OneHanded',0,false)) do if group~='bob' then assert(math.abs(q[4]-1)<.00001,'Shooting raised the existing weapon twice') end end
local a=Motion.sample('Walk',0,true);local b=Motion.sample('Walk',.4,true)
assert(math.abs(a.LegNeg[1]-b.LegNeg[1])>.03,'Source walk has no leg movement')
local loop=Motion.sample('Walk',Motion.clips.Walk.duration,true)
assert(math.abs(loop.ArmNeg[1]-a.ArmNeg[1])<.00001)
assert(Motion.group('Root',0,0)=='Body') -- caller excludes Root before classification
assert(Motion.group('Boot',-.28,.2)=='LegNeg' and Motion.group('Leg',.28,.75)=='LegPos')
assert(Motion.group('Sword blade',1,2.3)=='ArmPos')
assert(Motion.group('Rifle scope',.5,1.99)=='ArmPos' and Motion.group('Wrench jaw',1.12,2.12)=='ArmPos')
assert(Motion.group('Staff ember',1.03,3.23)=='ArmPos')
assert(Motion.group('Gold shield',-.87,1.5)=='ArmNeg' and Motion.group('Guard helm',0,2.58)=='Head')
assert(Motion.group('Arrow quiver',-.32,1.9)=='Body')
local parts=0
for kind in pairs(Motion.kinds) do
 for _,part in ipairs(Models[kind].parts) do
  local group=Motion.group(part.n,part.p[1],part.p[2]);assert(table.find(Motion.channels,group))
  local x,y,z=Motion.pivot(group,1.8);assert(x==x and y>0 and z==0);parts+=1
 end
end
print('PASS: 17 original motion clips, normalized/interpolated loops, idle identity, aim-preserving shooting, move/attack priorities and '..parts..' native parts mapped to body/weapon groups')
