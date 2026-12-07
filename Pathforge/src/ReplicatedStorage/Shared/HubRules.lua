-- Shared physical hub layout and server proximity checks. Never trust client station claims.
local H={}
H.Stations={
 Inventory={name="Loadout Hall",x=-39,z=281,range=14},
 Mutation={name="Mutation Shrine",x=39,z=281,range=14},
 Recruit={name="Recruitment Workshop",x=0,z=319,range=14},
 Battle={name="Battle Portal",x=0,z=243,range=17},
 Info={name="How to Play",x=-31,z=312,range=12},
}
function H.contains(p) return p and math.abs(p.X)<=68 and p.Z>=219 and p.Z<=337 end
function H.near(menu,p)
 local d=H.Stations[menu];return d~=nil and p~=nil and (p.X-d.x)^2+(p.Z-d.z)^2<=d.range^2 and math.abs(p.Y-3)<=10
end
function H.canOpen(menu,p,playing)
 if menu=="Inventory" then return true end
 return not playing and H.near(menu,p)
end
function H.permitAction(menu,action,p,playing)
 if action=="chart" then return (menu=="Mutation" or menu=="Recruit") and H.canOpen(menu,p,playing) end
 if action=="mutate" or action=="rerollMutation" or action=="swapMutation" or action=="clearMutation" or action=="chart" then return menu=="Mutation" and H.canOpen("Mutation",p,playing) end
 if action=="crate" or action=="recruit" then return menu=="Recruit" and H.canOpen("Recruit",p,playing) end
 return action=="equip" or action=="favorite" or action=="lockUnit"
end
function H.destination(menu,playing,busy)
 if playing or busy then return nil end
 if menu=="Lobby" then return {x=0,z=301} end
 local d=H.Stations[menu];if not d then return nil end
 local dx,dz=-d.x,281-d.z;local length=math.sqrt(dx*dx+dz*dz)
 return {x=d.x+dx/length*7,z=d.z+dz/length*7}
end
return H
