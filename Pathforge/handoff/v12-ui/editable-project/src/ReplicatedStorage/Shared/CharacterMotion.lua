-- Pure retargeting rules for the EXISTING native Part characters.
local Clips=require(if script then script.Parent.NativeAnimationClips else "./NativeAnimationClips")
local C={clips=Clips.clips,channels=Clips.channels}
C.kinds={Brawler=true,Sniper=true,Engineer=true,Pyromancer=true,Walker=true,Runner=true,Tank=true,Berserker=true,Healer=true,RoyalGuard=true,RoyalSwordsman=true,RoyalArcher=true,Sentinel=true}
C.attacks={Brawler="Punch",Sniper="Shoot_OneHanded",Engineer="PickUp",Pyromancer="Shoot_OneHanded",Walker="Punch",Runner="Punch",Tank="Punch",Berserker="SwordSlash",Healer="Shoot_OneHanded",RoyalGuard="Punch",RoyalSwordsman="SwordSlash",RoyalArcher="Shoot_OneHanded",Sentinel="Punch"}
function C.mode(kind,moving,attacking)
 if attacking then return C.attacks[kind] or "Punch" end
 if moving then return (kind=="Runner" or kind=="Berserker") and "Run" or "Walk" end
 return "Idle"
end
function C.group(name,x,y)
 local lower=name:lower()
 if name=="Leg" or name=="Boot" then return x<0 and "LegNeg" or "LegPos" end
 local weapon=lower:find("rifle",1,true) or lower:find("scope",1,true) or lower:find("muzzle",1,true) or lower:find("wrench",1,true) or lower:find("staff",1,true) or lower:find("sword",1,true) or lower:find("bow ",1,true) or lower:find("axe",1,true) or lower:find("shield",1,true) or name=="Armored fist" or name=="Steel knuckle"
 if name=="Arm" or weapon or (lower:find("repair cross",1,true) and math.abs(x)>.55) then return x<0 and "ArmNeg" or "ArmPos" end
 if y>2.2 and not lower:find("quiver",1,true) and not lower:find("standard",1,true) then return "Head" end
 return "Body"
end
function C.pivot(group,scale)
 if group=="Head" then return 0,2.05*scale,0 end
 if group=="ArmNeg" or group=="ArmPos" then return (group=="ArmNeg" and -.72 or .72)*scale,1.90*scale,0 end
 if group=="LegNeg" or group=="LegPos" then return (group=="LegNeg" and -.28 or .28)*scale,1.03*scale,0 end
 return 0,1.03*scale,0
end
function C.sample(name,time,looped)
 local clip=C.clips[name] or C.clips.Idle
 local timeInClip=looped and time%clip.duration or math.clamp(time,0,clip.duration)
 local frame=timeInClip/clip.duration*(#clip.frames-1)
 local index=math.min(math.floor(frame)+1,#clip.frames);local alpha=frame-math.floor(frame)
 local a,b=clip.frames[index],clip.frames[math.min(index+1,#clip.frames)]
 local result={bob=a[1]+(b[1]-a[1])*alpha}
 for i,group in ipairs(C.channels) do
  local at=2+(i-1)*4;local dot=0
  for k=0,3 do dot+=a[at+k]*b[at+k] end
  local sign=dot<0 and -1 or 1;local q={};local length=0
  for k=0,3 do local v=a[at+k]+(b[at+k]*sign-a[at+k])*alpha;q[k+1]=v;length+=v*v end
  length=math.sqrt(length);for k=1,4 do q[k]/=length end
  if name=="Shoot_OneHanded" then
   -- Preserve the existing rifle/bow/staff aim; transfer the source recoil
   -- relative to its first aiming frame instead of raising the weapon twice.
   local ref=clip.frames[1];local x,y,z,w=q[1],q[2],q[3],q[4]
   local rx,ry,rz,rw=-ref[at],-ref[at+1],-ref[at+2],ref[at+3]
   q={w*rx+x*rw+y*rz-z*ry,w*ry-x*rz+y*rw+z*rx,w*rz+x*ry-y*rx+z*rw,w*rw-x*rx-y*ry-z*rz}
  end
  result[group]=q
 end
 if name=="Shoot_OneHanded" or name=="SwordSlash" then
  -- Pack attacks use the negative-X hand; our rifle/sword/bow use positive X.
  result.ArmNeg,result.ArmPos=result.ArmPos,result.ArmNeg
  result.LegNeg,result.LegPos=result.LegPos,result.LegNeg
  for _,group in ipairs(C.channels) do local q=result[group];q[2]=-q[2];q[3]=-q[3] end
 end
 return result
end
return C
