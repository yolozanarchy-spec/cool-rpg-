-- All previews use the same cached Walker flow fields as the original entrance.
local R={}
function R.snapshot(g,primary)
 local profile=table.clone(g.enemyDefs.Walker);profile.Name="Walker"
 local path,mode,a,b
 if primary then path,mode,a,b=primary.path,primary.mode,primary.peaceTime,primary.combatTime
 else path,mode,a,b=g.nav:route(g.grid:key(g.grid.spawn.x,g.grid.spawn.z),profile) end
 local list={{id="Primary",number=1,colorIndex=1,state="Active",x=g.grid.spawn.x,z=g.grid.spawn.z,path=path or {},mode=mode,peaceTime=a,combatTime=b}}
 if not g.siege then
  local count=0
  for i,p in ipairs(g.grid.portalSites or {}) do if p.state=="Active" or p.state=="Warning" then
   count+=1;if count>(g.config.MaxExtraPortals or 4) then break end
   local route,choice,peace,fight=g.nav:route(g.grid:key(p.x,p.z),profile)
   local number=(p.portalID or i)+1
   table.insert(list,{id="Portal"..(p.portalID or i),number=number,colorIndex=number,state=p.state,x=p.x,z=p.z,path=route or {},mode=choice,peaceTime=peace,combatTime=fight})
  end end
 end
 table.sort(list,function(a,b) return a.number<b.number end)
 return list
end
return R
