local P={};P.__index=P
function P.new(g) return setmetatable({g=g,interval=g.config.PortalInterval or 5,nextThreshold=g.config.PortalInterval or 5,serial=0,cursor=0},P) end
function P:update()
 local g=self.g;if not g.config.PortalExpansion or g.siege or g.phase~="Combat" then return end
 if g.wave>self.nextThreshold then
  self.nextThreshold+=self.interval
  local choices={};for _,site in ipairs(g.grid.portalSites or {}) do if site.state=="Dormant" then table.insert(choices,site) end end
  if #choices>0 and self.serial<(g.config.MaxExtraPortals or 4) then
   local p=choices[g.random(1,#choices)];self.serial+=1;p.portalID=self.serial;p.state="Warning";p.opensAt=g.realTime+(g.config.PortalWarning or 12)
   g.message="A new enemy portal is forming! Guard the Core.";g:effect(p.x,p.z,p.x,p.z,"PortalWarning")
  end
 end
 for _,site in ipairs(g.grid.portalSites or {}) do if site.state=="Warning" and g.realTime>=site.opensAt then site.state="Active";g.message="An additional enemy portal is now active." end end
end
function P:active()
 local list={self.g.grid.spawn};for _,p in ipairs(self.g.grid.portalSites or {}) do if p.state=="Active" then table.insert(list,p) end end;return list
end
function P:nextSpawn()
 local list=self:active();self.cursor=self.cursor%#list+1;return list[self.cursor]
end
return P
