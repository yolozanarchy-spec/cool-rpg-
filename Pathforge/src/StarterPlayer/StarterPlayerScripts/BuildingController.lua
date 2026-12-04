local UIS=game:GetService("UserInputService")
local B={};B.__index=B
function B.new(context)
 local self=setmetatable({c=context,mode=nil,rotation=0,drag=false,sent={},timer=0},B)
 UIS.InputBegan:Connect(function(input,processed)
  if processed then return end
  if input.UserInputType==Enum.UserInputType.MouseButton2 then self:setMode(nil)
  elseif input.UserInputType==Enum.UserInputType.MouseButton1 then self.drag=true;self.sent={};self.lastDrag=nil;self:click()
  elseif input.KeyCode==Enum.KeyCode[context.config.Controls.Cancel] then self:setMode(nil);context.select(nil)
  elseif input.KeyCode==Enum.KeyCode[context.config.Controls.Rotate] then self.rotation=(self.rotation+90)%360;context.ui:setMode(self.mode,self.rotation)
  else
   local keys={};for _,name in ipairs(context.config.Controls.TowerKeys) do table.insert(keys,Enum.KeyCode[name]) end;table.insert(keys,Enum.KeyCode[context.config.Controls.Wall])
   local index=table.find(keys,input.KeyCode);if index then self:setMode(({"Brawler","Sniper","Summoner","Banker","Engineer","Wall"})[index]) end
  end
 end)
 UIS.InputEnded:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 then self.drag=false end end)
 return self
end
function B:setMode(mode) self.mode=mode;self.c.ui:setMode(mode,self.rotation);if mode then self.c.select(nil) end end
function B:overUI()
 local mouse=UIS:GetMouseLocation()
 for _,obj in ipairs(game:GetService("Players").LocalPlayer.PlayerGui:GetGuiObjectsAtPosition(mouse.X,mouse.Y)) do
  if obj:IsDescendantOf(self.c.ui.gui) then return true end
 end
 return false
end
function B:click(forcedX,forcedZ)
 if self:overUI() then return end
 local c=self.c;local x,z=c.camera:cell();if forcedX then x,z=forcedX,forcedZ end;if not x then return end
 if self.mode=="Wall" then self.lastDrag={x=x,z=z} end
 if not self.mode then c.select({x=x,z=z});return end
 local ok,reason=c.rules.validate(c.state,self.mode,x,z,c.config,c.defs)
 if not ok then c.ui:notify(reason,false);return end
 local key=x..":"..z;if self.sent[key] then return end;self.sent[key]=true
 if self.mode=="Spawn" or self.mode=="Goal" then c.action(string.lower(self.mode),{x=x,z=z})
 else c.action("place",{kind=self.mode,x=x,z=z,rotation=self.rotation}) end
end
function B:update(dt)
 local c=self.c;self.timer+=dt
 if self:overUI() then c.visual:placement(nil);return end
 if self.mode then
  local x,z=c.camera:cell()
  if x then
   local key=x..":"..z..":"..self.mode..":"..tostring(c.revision)
   if key~=self.previewKey then self.previewKey=key;self.previewOK,self.previewReason=c.rules.validate(c.state,self.mode,x,z,c.config,c.defs) end
   local mounted=false;if c.state then for _,w in ipairs(c.state.walls) do if w.x==x and w.z==z then mounted=true;break end end end
   c.visual:placement(x,z,self.previewOK,self.rotation,mounted)
   c.ui.tool.Text=string.upper(self.mode).."  ·  "..(self.previewReason or "").."  ·  R rotates / Right click cancels"
  else c.visual:placement(nil) end
  if self.drag and self.mode=="Wall" and self.timer>=.07 then self.timer=0
   local tx,tz=c.camera:cell()
   if tx and self.lastDrag then
    local lx,lz=self.lastDrag.x,self.lastDrag.z
    if math.abs(tx-lx)>math.abs(tz-lz) then lx+=math.sign(tx-lx) else lz+=math.sign(tz-lz) end
    self:click(lx,lz)
   else self:click() end
  end
 else c.visual:placement(nil) end
end
return B
