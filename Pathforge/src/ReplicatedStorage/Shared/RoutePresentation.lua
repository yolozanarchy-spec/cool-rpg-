-- Pure route geometry. Shared suffixes draw once; each entrance retains its color.
local R={}
R.Palette={{.43,.87,.80},{.98,.67,.36},{.71,.61,.96},{.44,.72,1},{.96,.52,.70}}
R.SharedColor={.88,.92,.88}
function R.color(index) return R.Palette[((index or 1)-1)%#R.Palette+1] end
function R.plan(state,n,limit)
 local raw=state.portalRoutes
 if not raw then raw={{id="Primary",colorIndex=1,state="Active",mode=state.routeMode,path=state.path or {}}} end
 local routes={};local segments={};local byEdge={};local fingerprints={}
 for _,source in ipairs(raw) do
  if #routes>=(limit or 5) then break end
  if source.state=="Active" or source.state=="Warning" then
   local path=source.path or {};local valid=true
   for i,k in ipairs(path) do
    if type(k)~="number" or k%1~=0 or k<1 or k>n*n then valid=false;break end
    if i>1 then local prev=path[i-1];if math.abs((prev-1)%n-(k-1)%n)+math.abs(math.floor((prev-1)/n)-math.floor((k-1)/n))~=1 then valid=false;break end end
   end
   if valid then
    local route={id=source.id or tostring(#routes+1),colorIndex=source.colorIndex or #routes+1,state=source.state,path=path,mode=source.mode}
    table.insert(routes,route);table.insert(fingerprints,route.id..":"..route.colorIndex..":"..route.state..":"..tostring(route.mode)..":"..table.concat(path,","))
    for i=2,#path do local a,b=path[i-1],path[i];local key=math.min(a,b)..":"..math.max(a,b);local segment=byEdge[key]
     if segment then segment.shared=true;if route.state=="Active" then segment.state="Active" end
     else segment={a=a,b=b,colorIndex=route.colorIndex,state=route.state,shared=false};byEdge[key]=segment;table.insert(segments,segment) end
    end
   end
  end
 end
 return {routes=routes,segments=segments,key=table.concat(fingerprints,"|")}
end
return R
