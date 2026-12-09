-- UpdateAsync adapter is injected so lease/saving rules can be tested outside Studio.
local Collection=require(if script then script.Parent.CollectionService else "./CollectionService")
local R={};R.__index=R
function R.new(backend,server,clock) return setmetatable({backend=backend,server=server,clock=clock,serial=0,sessions={}},R) end
function R:load(owner)
 self.serial+=1;local token=self.server..":"..self.serial;local now=self.clock();local locked=false;local data=nil
 local ok=pcall(function()
  self.backend.update("player_"..owner,function(old)
   locked=false;data=nil
   if type(old)=="table" and type(old.lease)=="table" and (tonumber(old.lease.expires) or 0)>now then locked=true;return nil end
   data=Collection.sanitize(type(old)=="table" and old.data or nil)
   return {data=data,lease={token=token,expires=now+180}}
  end)
 end)
 if not ok then self.sessions[owner]={persistent=false,message="Session only: cloud save unavailable. Rejoin a published game to retry."};return Collection.fresh(),"SessionOnly" end
 if locked or not data then return nil,"Locked" end
 self.sessions[owner]={token=token,persistent=true,message="Cloud save active"};return Collection.sanitize(data),"Loaded"
end
function R:save(owner,profile,release)
 local s=self.sessions[owner];if not s or not s.persistent then return false,"SessionOnly" end
 if s.saving then return false,"Busy" end;s.saving=true
 local data=Collection.sanitize(profile);local accepted=false;local now=self.clock()
 local ok=pcall(function()
  self.backend.update("player_"..owner,function(old)
   accepted=false
   if type(old)~="table" or type(old.lease)~="table" or old.lease.token~=s.token then return nil end
   accepted=true;return {data=data,lease=not release and {token=s.token,expires=now+180} or nil}
  end)
 end)
 s.saving=false
 if not ok then s.message="Save pending: connection interrupted";return false,"Unavailable" end
 if not accepted then s.persistent=false;s.message="Save lock lost: this session will not overwrite cloud data";return false,"LeaseLost" end
 s.message=release and "Saved" or "Cloud save active";return true
end
function R:status(owner) local s=self.sessions[owner];return s and s.message or "Loading inventory…" end
return R
