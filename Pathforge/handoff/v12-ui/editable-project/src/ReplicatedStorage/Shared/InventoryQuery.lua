-- Pure display queries; ownership and transactions stay on the server.
local Q={}
function Q.select(profile,options)
 local o=options or {};local equipped={};for _,id in ipairs(profile.loadout or {}) do equipped[id]=true end
 local result={};local search=string.lower(o.search or "")
 for _,u in ipairs(profile.units or {}) do
  local filter=o.filter or "All";local mutation=o.mutation or "All"
  local fits=(filter=="All" or filter=="Equipped" and equipped[u.id] or filter=="Favorites" and u.favorite or filter=="Locked" and u.locked)
  fits=fits and (not o.kind or o.kind=="All" or u.kind==o.kind)
  fits=fits and (mutation=="All" or mutation=="Normal" and u.mutation=="" or u.mutation==mutation)
  fits=fits and (search=="" or string.find(string.lower(u.kind.." "..u.id.." "..u.mutation),search,1,true)~=nil)
  if fits then table.insert(result,u) end
 end
 local mode=o.sort or "Newest"
 table.sort(result,function(a,b)
  if mode=="Name" and a.kind~=b.kind then return a.kind<b.kind end
  if mode=="Mutation" and a.mutation~=b.mutation then return a.mutation<b.mutation end
  local ai,bi=tonumber(a.id:sub(2)) or 0,tonumber(b.id:sub(2)) or 0
  return mode=="Oldest" and ai<bi or mode~="Oldest" and ai>bi
 end)
 return result
end
return Q
