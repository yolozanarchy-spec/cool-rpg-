-- Pure server-owned profile transactions. Persistence is a separate Roblox adapter.
local C=require(if script then script.Parent.Parent.Parent.ReplicatedStorage.Shared.CollectionDefinitions else "../../ReplicatedStorage/Shared/CollectionDefinitions")
local D=require(if script then script.Parent.Parent.Parent.ReplicatedStorage.Shared.TowerDefinitions else "../../ReplicatedStorage/Shared/TowerDefinitions")
local M=require(if script then script.Parent.MutationService else "./MutationService")
local S={};S.__index=S
local function integer(v,lo,hi) return type(v)=="number" and v==v and v%1==0 and v>=lo and v<=hi end
function S.new() return setmetatable({profiles={},random=math.random},S) end
function S.fresh()
 local p={version=1,coins=300,charts=3,serial=0,units={},loadout={},revision=0}
 for _,kind in ipairs({"Brawler","Sniper","Summoner","Banker","Engineer","Sniper","Sniper"}) do
  p.serial+=1;local id="u"..p.serial;table.insert(p.units,{id=id,kind=kind,mutation=""});if #p.loadout<6 then table.insert(p.loadout,id) end
 end
 return p
end
function S.sanitize(raw)
 if type(raw)~="table" or raw.version~=1 then return S.fresh() end
 local p={version=1,coins=integer(raw.coins,0,10000000) and raw.coins or 0,charts=integer(raw.charts,0,10000) and raw.charts or 0,serial=0,units={},loadout={},revision=0}
 local seen={}
 for _,u in ipairs(type(raw.units)=="table" and raw.units or {}) do
  if #p.units>=C.InventoryLimit then break end
  if type(u)=="table" and type(u.id)=="string" and u.id:match("^u%d+$") and #u.id<12 and D[u.kind] and not seen[u.id] then
   local idnum=tonumber(u.id:sub(2));p.serial=math.max(p.serial,idnum);seen[u.id]=true
   table.insert(p.units,{id=u.id,kind=u.kind,mutation=type(u.mutation)=="string" and M.compatible(u.kind,u.mutation,D) and u.mutation or "",favorite=u.favorite==true,locked=u.locked==true})
  end
 end
 if #p.units==0 then return S.fresh() end
 if integer(raw.serial,0,1000000000) then p.serial=math.max(p.serial,raw.serial) end
 local equipped={}
 for i=1,C.Slots do local id=type(raw.loadout)=="table" and raw.loadout[i]
  p.loadout[i]=type(id)=="string" and seen[id] and not equipped[id] and id or "";equipped[p.loadout[i]]=true
 end
 return p
end
function S:unit(owner,id)
 local p=self.profiles[owner];if not p then return nil end
 for _,u in ipairs(p.units) do if u.id==id then return u end end
 return nil
end
function S:freezeLoadout(owner)
 local p=self.profiles[owner];local out={};if not p then return out end
 for i=1,C.Slots do local u=self:unit(owner,p.loadout[i]);out[i]=u and table.clone(u) or {id="",kind="",mutation=""} end
 return out
end
function S:action(owner,action,payload,busy)
 local p=self.profiles[owner];if not p then return false,"Inventory is still loading" end
 if busy then return false,"Return to the lobby and leave the queue to edit your collection" end
 if type(payload)~="table" then return false,"Invalid collection request" end
 if action=="equip" then
  if not integer(payload.slot,1,C.Slots) then return false,"Choose one of six slots" end
  local u=self:unit(owner,payload.unitID);if not u then return false,"You do not own that unit" end
  local previous=p.loadout[payload.slot]
  for i=1,C.Slots do if p.loadout[i]==u.id then p.loadout[i]=previous;break end end
  p.loadout[payload.slot]=u.id
 elseif action=="favorite" or action=="lockUnit" then
  local u=self:unit(owner,payload.unitID)
  if not u or type(payload.active)~="boolean" then return false,"Choose an owned unit and a valid setting" end
  u[action=="favorite" and "favorite" or "locked"]=payload.active
 elseif action=="swapMutation" then
  local a=self:unit(owner,payload.unitID);local b=self:unit(owner,payload.otherID)
  if not a or not b or a==b then return false,"Choose two different owned units" end
  if a.locked or b.locked then return false,"Unlock both units at the Loadout Hall first" end
  if a.mutation==b.mutation then return false,"These units already have the same mutation" end
  if not M.compatible(a.kind,b.mutation,D) or not M.compatible(b.kind,a.mutation,D) then return false,"Both transferred mutations must be compatible" end
  if p.charts<1 then return false,"Swapping mutations costs one talent chart" end
  a.mutation,b.mutation=b.mutation,a.mutation;p.charts-=1
 elseif action=="clearMutation" then
  local u=self:unit(owner,payload.unitID)
  if not u or u.mutation=="" then return false,"Choose a mutated owned unit" end
  if u.locked then return false,"Unlock this unit at the Loadout Hall first" end
  u.mutation=""
 elseif action=="rerollMutation" then
  local u=self:unit(owner,payload.unitID)
  if not u then return false,"Choose an owned unit" end
  if u.locked then return false,"Unlock this unit at the Loadout Hall first" end
  if p.charts<1 then return false,"A talent chart is required" end
  local choices={};for id in pairs(M.definitions) do if id~=u.mutation and M.compatible(u.kind,id,D) then table.insert(choices,id) end end;table.sort(choices)
  if #choices==0 then return false,"No compatible alternative mutation" end
  u.mutation=choices[self.random(1,#choices)];p.charts-=1
 elseif action=="mutate" then
  local u=self:unit(owner,payload.unitID)
  if not u or type(payload.mutation)~="string" or not M.definitions[payload.mutation] or not M.compatible(u.kind,payload.mutation,D) then return false,"Choose a compatible mutation for an owned unit" end
  if u.locked then return false,"Unlock this unit at the Loadout Hall first" end
  if u.mutation==payload.mutation then return false,"That mutation is already applied" end
  if p.charts<1 then return false,"A talent chart is required" end
  p.charts-=1;u.mutation=payload.mutation
 elseif action=="chart" then
  if p.coins<C.ChartCost or p.charts>=10000 then return false,"Not enough Forge Coins or chart limit reached" end
  p.coins-=C.ChartCost;p.charts+=1
 elseif action=="crate" or action=="recruit" then
  if #p.units>=C.InventoryLimit then return false,"Inventory is full" end
  local cost=action=="crate" and C.CrateCost or C.RecruitCost
  if p.coins<cost then return false,"Not enough Forge Coins" end
  local kind=payload.kind
  if action=="crate" then kind=C.Active[self.random(1,#C.Active)] end
  if type(kind)~="string" or not table.find(C.Active,kind) then return false,"This tower is not available in this update" end
  p.coins-=cost;p.serial+=1;local u={id="u"..p.serial,kind=kind,mutation=""};table.insert(p.units,u)
  p.revision+=1;p.lastRecruit={unitID=u.id,kind=kind,source=action,revision=p.revision};return true,"Recruited "..kind.." · "..u.id
 else return false,"Unknown collection action" end
 p.revision+=1;return true,"Collection updated"
end
function S:reward(owner,coins,charts)
 local p=self.profiles[owner];if not p then return end
 p.coins=math.min(10000000,p.coins+math.max(0,math.floor(coins)));p.charts=math.min(10000,p.charts+math.max(0,math.floor(charts or 0)));p.revision+=1
end
function S:snapshot(owner)
 local p=self.profiles[owner];if not p then return nil end
 local units={};for _,u in ipairs(p.units) do table.insert(units,table.clone(u)) end
 return {coins=p.coins,charts=p.charts,units=units,loadout=table.clone(p.loadout),revision=p.revision,lastRecruit=p.lastRecruit and table.clone(p.lastRecruit)}
end
return S
