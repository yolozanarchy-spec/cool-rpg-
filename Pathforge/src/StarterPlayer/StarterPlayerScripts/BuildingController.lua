-- Input is routed through InputController so the same tools work on mouse and gamepad.
local UIS=game:GetService("UserInputService")
local Players=game:GetService("Players")
local B={};B.__index=B
function B.new(context)
 return setmetatable({c=context,mode=nil,rotation=0,drag=false,sent={},timer=0},B)
end
function B:setMode(mode)
 if mode and (not self.c.state or not self.c.state.buildMode) then self.c.ui:notify("Enter Build Mode with B or the Build Mode button first.",false);return end
 if mode=="Supplies" then self.c.ui.supplyOpen=true;if self.c.camera.gamepad then game:GetService("GuiService").SelectedObject=self.c.ui.supplyButtons.Wall end;return end
 self.mode=mode;self.relocating=nil;self.sent={};self.lastDrag=nil;self.previewKey=nil
 self.c.ui:setMode(mode,self.rotation);if mode then self.c.select(nil) end
end
function B:relocate(tower)
 self:setMode(tower.kind);local stats=table.clone(tower.baseStats or tower.stats);if tower.wall then stats.Range=(stats.Range or 0)*2 end
 self.relocating={x=tower.x,z=tower.z,kind=tower.kind,stats=stats,id=tower.id}
 self.c.ui:notify("Choose a destination. Level, XP, upgrades and health are preserved.",true)
end
function B:rotate() self.rotation=(self.rotation+90)%360;self.c.ui:setMode(self.mode,self.rotation) end
function B:cancel() self:setMode(nil);self.c.select(nil);self.drag=false end
function B:overUI()
 if self.c.camera.gamepad then return false end
 local mouse=UIS:GetMouseLocation()
 for _,obj in ipairs(Players.LocalPlayer.PlayerGui:GetGuiObjectsAtPosition(mouse.X,mouse.Y)) do
  if obj.Visible and (obj:IsDescendantOf(self.c.ui.gui) or (self.c.lobby and obj:IsDescendantOf(self.c.lobby.gui)) or (self.c.prompts and obj:IsDescendantOf(self.c.prompts.gui))) then return true end
 end
 return false
end
function B:validate(x,z)
 local c=self.c
 if c.matchRole~="Defender" then return false,"Only blue defenders build" end
 if not c.state then return false,"Waiting for server" end
 if not c.state.buildMode then return false,"Enter Build Mode first" end
 local kind,card=self:card();if not kind then return false,"This loadout slot is empty" end
 local defs=table.clone(c.defs);if card then defs[kind]=card.stats end
 if self.relocating then
  if c.state.phase~="Preparation" then return false,"Relocate between waves" end
  if x==self.relocating.x and z==self.relocating.z then return false,"Choose another cell" end
  local copy=table.clone(c.state);copy.towers={};copy.money=math.huge
  for _,t in ipairs(c.state.towers) do if t.id~=self.relocating.id then table.insert(copy.towers,t) end end
  local ok,reason=c.rules.validate(copy,kind,x,z,c.config,defs)
  if not ok then return ok,reason end
 else
  local ok,reason=c.rules.validate(c.state,kind,x,z,c.config,defs)
  if not ok then return ok,reason end
 end
 if c.camera.mode=="Character" then
  local root=c.player.Character and c.player.Character:FindFirstChild("HumanoidRootPart")
  if not root then return false,"Character is not ready" end
  local position=c.visual:pos(x,z,root.Position.Y)
  if (position-root.Position).Magnitude>(c.config.CharacterBuildRange or (c.config.Player and c.config.Player.BuildRange) or 32) then return false,"Move closer or switch to Commander" end
 end
 return true,self.relocating and "Relocation · no charge / no healing" or "Valid placement"
end
function B:card()
 local slot=self.mode and tonumber(self.mode:match("^Slot(%d)$"))
 if slot then local card=self.c.state and self.c.state.loadout and self.c.state.loadout[slot];return card and card.kind~="" and card.kind or nil,card,slot end
 return self.mode,nil,nil
end
function B:click(forcedX,forcedZ)
 if self.c.matchRole~="Defender" then return end
 if self:overUI() then return end
 local c=self.c;local x,z=c.camera:cell();if forcedX then x,z=forcedX,forcedZ end;if not x then return end
 if self.mode=="Wall" then self.lastDrag={x=x,z=z} end
 if not self.mode then
  if c.camera.mode=="Character" then
   local root=c.player.Character and c.player.Character:FindFirstChild("HumanoidRootPart")
   if not root or (c.visual:pos(x,z,root.Position.Y)-root.Position).Magnitude>((c.config.Player and c.config.Player.InteractionRange) or c.config.InteractionRange or 14) then c.ui:notify("Approach the tower or switch to Commander.",false);return end
  end
  c.select({x=x,z=z});return
 end
 local ok,reason=self:validate(x,z);if not ok then c.ui:notify(reason,false);return end
 local key=x..":"..z;if self.sent[key] then return end;self.sent[key]=true
 if self.relocating then
  c.action("relocate",{x=self.relocating.x,z=self.relocating.z,toX=x,toZ=z});self.pendingRelocation={x=x,z=z,id=self.relocating.id}
 elseif self.mode=="Spawn" or self.mode=="Goal" then c.action(string.lower(self.mode),{x=x,z=z})
 else local kind,_,slot=self:card();c.action("place",{kind=kind,slot=slot,x=x,z=z,rotation=self.rotation}) end
end
function B:beginPlace() self.drag=true;self.sent={};self.lastDrag=nil;self:click() end
function B:endPlace() self.drag=false end
function B:update(dt)
 local c=self.c;self.timer+=dt
 if c.state and not c.state.buildMode and self.mode then self:cancel() end
 if c.matchRole~="Defender" or (c.lobby and c.lobby:isModal()) then c.visual:placement(nil);return end
 if self.pendingRelocation and c.state then
  for _,t in ipairs(c.state.towers) do if t.id==self.pendingRelocation.id and t.x==self.pendingRelocation.x and t.z==self.pendingRelocation.z then
   local selection={x=t.x,z=t.z};self.pendingRelocation=nil;self:setMode(nil);c.select(selection);break
  end end
 end
 if self:overUI() or c.ui.radialOpen or c.ui.choicePanel.Visible or (c.mini and c.mini.active) then c.visual:placement(nil);return end
 if self.mode then
  local x,z=c.camera:cell()
  if x then
   local key=x..":"..z..":"..self.mode..":"..tostring(c.revision)..":"..c.camera.mode
   if key~=self.previewKey or c.camera.mode=="Character" then self.previewKey=key;self.previewOK,self.previewReason=self:validate(x,z) end
   local mounted=false;if c.state then for _,w in ipairs(c.state.walls) do if w.x==x and w.z==z then mounted=true;break end end end
   local kind,card=self:card();local supplies=require(game:GetService("ReplicatedStorage").Shared.BuildingDefinitions);local stats=self.relocating and self.relocating.stats or (card and card.stats or c.defs[kind] or supplies.Types[kind])
   local radius=kind~="King" and stats and (stats.Range or 0) or 0;if mounted then radius*=.5 end
   c.visual:placement(x,z,self.previewOK,self.rotation,mounted,radius)
   local cost=self.relocating and "MOVE · FREE" or (self.mode=="Wall" and ((c.state and c.state.freeWallsRemaining or 0)>0 and "FREE WALL" or "$"..c.config.WallCost) or (stats and "$"..stats.Cost or "LAYOUT"))
   c.ui.tool.Text=string.upper(kind or "Empty slot").." · "..cost.." · "..self.previewReason.." · "..(mounted and "PROTECTED / HALF RANGE" or "GROUND")
  else c.visual:placement(nil) end
  if self.drag and self.mode=="Wall" and self.timer>=.08 then
   self.timer=0;local tx,tz=c.camera:cell()
   if tx and self.lastDrag then local lx,lz=self.lastDrag.x,self.lastDrag.z;if math.abs(tx-lx)>math.abs(tz-lz) then lx+=math.sign(tx-lx) else lz+=math.sign(tz-lz) end;self:click(lx,lz) else self:click() end
  end
 else c.visual:placement(nil) end
end
return B
