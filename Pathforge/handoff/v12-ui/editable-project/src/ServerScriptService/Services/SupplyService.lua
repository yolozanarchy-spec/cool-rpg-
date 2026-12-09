local D=require(if script then script.Parent.Parent.Parent.ReplicatedStorage.Shared.BuildingDefinitions else "../../ReplicatedStorage/Shared/BuildingDefinitions")
local S={};S.__index=S
function S.new(g) return setmetatable({g=g},S) end
function S:place(owner,kind,x,z,rotation)
 local g=self.g;local grid=g.grid;local k=grid:key(x,z);local def=D.Types[kind]
 if grid.walls[k] or grid.towers[k] or grid.supplies[k] then return false,"Cell occupied" end
 local count=0;for _,v in pairs(grid.supplies) do if v.kind==kind then count+=1 end end
 if count>=def.Limit then return false,"Supply limit reached" end
 if g.money<def.Cost then return false,"Not enough money" end
 local s={id=g:nextID(),owner=owner,kind=kind,x=x,z=z,rotation=rotation or 0,paidCost=def.Cost}
 grid.supplies[k]=s;g.money-=def.Cost
 if kind=="Teleporter" then
  local partner=nil;for key,other in pairs(grid.supplies) do if key~=k and other.owner==owner and other.kind==kind and not other.peer and (not partner or other.id<partner.id) then partner=other end end
  if partner then s.peer=grid:key(partner.x,partner.z);partner.peer=k end
 end
 grid:touch();return true,kind=="Teleporter" and (s.peer and "Teleporter pair linked" or "Place a second teleporter to link this endpoint") or "Supply placed"
end
function S:remove(owner,x,z)
 local g=self.g;if not g.buildModes[owner] then return false,"Enter Build Mode first" end
 if not g.grid:available(x,z) then return false,"Invalid supply" end
 local k=g.grid:key(x,z);local s=g.grid.supplies[k];if not s or s.owner~=owner then return false,"Not your supply" end
 if s.peer and g.grid.supplies[s.peer] then g.grid.supplies[s.peer].peer=nil end
 g.money+=math.floor(s.paidCost*g.config.SellFraction);g.grid.supplies[k]=nil;g.grid:touch();return true
end
function S:peer(key)
 local s=self.g.grid.supplies[key];return s and s.kind=="Teleporter" and s.peer
end
function S:teleport(unit,from,to)
 if self:peer(from)~=to then return false end
 if self.g.time<(unit.teleportAt or 0) then return false end
 local grid=self.g.grid;unit.x=(to-1)%grid.n+1;unit.z=math.floor((to-1)/grid.n)+1;unit.teleportAt=self.g.time+D.Types.Teleporter.Cooldown
 self.g:effect(unit.x,unit.z,unit.x,unit.z,"Teleport");return true
end
function S:speed(x,z)
 local s=self.g.grid.supplies[self.g.grid:key(math.floor(x+.5),math.floor(z+.5))];return s and s.kind=="Road" and D.Types.Road.Speed or 1
end
function S:update(_dt)
 local g=self.g
 for _,e in pairs(g.enemies.units) do if e.hp>0 and g.time>=(e.spikeAt or 0) then
  local s=g.grid.supplies[g.grid:key(math.floor(e.x+.5),math.floor(e.z+.5))]
  if s and s.kind=="Spikes" then e.spikeAt=g.time+D.Types.Spikes.Cooldown;g.combat.enemy(g,e,D.Types.Spikes.Damage,nil);g:effect(s.x,s.z,e.x,e.z,"Spikes") end
 end end
end
function S:snapshot() local out={};for _,s in pairs(self.g.grid.supplies) do table.insert(out,table.clone(s)) end;return out end
return S
