-- Presentation only: the server owns clocks, session IDs, answers, scores and rewards.
local GuiService=game:GetService("GuiService")
local M={};M.__index=M
local colors={bg=Color3.fromRGB(22,32,39),line=Color3.fromRGB(70,99,99),text=Color3.fromRGB(232,239,224),muted=Color3.fromRGB(153,179,173),accent=Color3.fromRGB(92,219,180),gold=Color3.fromRGB(237,190,100)}
local function rounded(object) local x=Instance.new("UICorner");x.CornerRadius=UDim.new(0,9);x.Parent=object end
local function text(parent,value,pos,size,n,color)
 local t=Instance.new("TextLabel");t.BackgroundTransparency=1;t.Position=pos;t.Size=size;t.Text=value;t.TextWrapped=true;t.Font=Enum.Font.GothamMedium;t.TextSize=n or 14;t.TextColor3=color or colors.text;t.Parent=parent;return t
end
function M.new(c)
 local self=setmetatable({c=c,active=nil,gamepad=false,selectedNode=1},M)
 local gui=Instance.new("ScreenGui");gui.Name="PathforgeMiniGames";gui.ResetOnSpawn=false;gui.DisplayOrder=20;gui.Enabled=false;gui.Parent=c.player:WaitForChild("PlayerGui");self.gui=gui
 local scale=Instance.new("UIScale");scale.Parent=gui;self.scale=scale
 local panel=Instance.new("Frame");panel.Name="StationPanel";panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.5);panel.Size=UDim2.fromOffset(580,430);panel.BackgroundColor3=colors.bg;panel.Parent=gui;rounded(panel)
 local stroke=Instance.new("UIStroke");stroke.Color=colors.line;stroke.Parent=panel
 self.title=text(panel,"",UDim2.fromOffset(24,18),UDim2.fromOffset(532,34),22)
 self.subtitle=text(panel,"The defense continues while you work.",UDim2.fromOffset(24,55),UDim2.fromOffset(532,26),12,colors.muted)
 self.round=text(panel,"",UDim2.fromOffset(24,86),UDim2.fromOffset(532,28),14,colors.gold)
 self.instruction=text(panel,"",UDim2.fromOffset(24,117),UDim2.fromOffset(532,55),14)
 local bar=Instance.new("Frame");bar.Position=UDim2.fromOffset(46,203);bar.Size=UDim2.fromOffset(488,35);bar.BackgroundColor3=Color3.fromRGB(46,64,67);bar.Parent=panel;rounded(bar);self.bar=bar
 local zone=Instance.new("Frame");zone.BackgroundColor3=colors.accent;zone.BackgroundTransparency=.25;zone.BorderSizePixel=0;zone.Size=UDim2.fromScale(.3,1);zone.Parent=bar;rounded(zone);self.zone=zone
 local needle=Instance.new("Frame");needle.AnchorPoint=Vector2.new(.5,.5);needle.Size=UDim2.new(0,5,1,12);needle.Position=UDim2.fromScale(.5,.5);needle.BackgroundColor3=colors.gold;needle.BorderSizePixel=0;needle.Parent=bar;self.needle=needle
 self.nodes={};self.nodeLabels={}
 for i=1,4 do
  local b=Instance.new("TextButton");b.Position=UDim2.fromOffset(44+(i-1)*125,185);b.Size=UDim2.fromOffset(114,95);b.BackgroundColor3=Color3.fromRGB(47,65,69);b.TextColor3=colors.text;b.Font=Enum.Font.GothamBold;b.TextSize=20;b.Text=tostring(i);b.Selectable=true;b:SetAttribute("MiniNode",i);b.Parent=panel;rounded(b)
  b.Activated:Connect(function() self:node(i) end);self.nodes[i]=b
 end
 local strike=Instance.new("TextButton");strike.Position=UDim2.fromOffset(164,264);strike.Size=UDim2.fromOffset(252,46);strike.BackgroundColor3=Color3.fromRGB(54,121,100);strike.TextColor3=colors.text;strike.Font=Enum.Font.GothamBold;strike.TextSize=15;strike.Text="STRIKE · E / A";strike.Selectable=true;strike.Parent=panel;rounded(strike);strike.Activated:Connect(function() self:confirm() end);self.strike=strike
 self.feedback=text(panel,"",UDim2.fromOffset(24,316),UDim2.fromOffset(532,34),13,colors.accent)
 local cancel=Instance.new("TextButton");cancel.Position=UDim2.fromOffset(194,371);cancel.Size=UDim2.fromOffset(192,31);cancel.BackgroundColor3=Color3.fromRGB(68,63,61);cancel.Text="CANCEL · Esc / B";cancel.TextColor3=colors.muted;cancel.Font=Enum.Font.GothamMedium;cancel.TextSize=12;cancel.Selectable=true;cancel:SetAttribute("MiniCancel",true);cancel.Parent=panel;rounded(cancel);cancel.Activated:Connect(function() self:cancel() end)
 return self
end
function M:setInputMethod(gamepad) self.gamepad=gamepad end
function M:now() return self.anchorTime+(os.clock()-self.anchorClock) end
function M:sync(state)
 local all=state.minigames or (state.player and state.player.mini) or {}
 if all.id then all={active=all} end
 local active=all.active
 if active then
  if not self.active or self.active.id~=active.id then
   self.selectedNode=1;self.c.action("sprint",{active=false});self.c.building:endPlace();self.c.repairHold(nil,false);self.c.ui:toggleRadial(false);self.c.ui.choicePanel.Visible=false;GuiService.SelectedObject=nil
   if self.c.camera.mode=="Character" and self.c.camera.controls then self.c.camera.controls:Disable() end
  end
  self.active=active;self.anchorTime=active.serverTime or all.serverTime or state.time or 0;self.anchorClock=os.clock();self.gui.Enabled=true
  if active.sequence then self.sequence=table.clone(active.sequence) end
 else
  if self.active then
   self.active=nil;self.gui.Enabled=false;GuiService.SelectedObject=nil
   if self.c.camera.mode=="Character" and self.c.camera.controls and not (self.c.lobby and self.c.lobby.inventory.Visible) then self.c.camera.controls:Enable() end
  end
  local result=all.lastResult
  if result and result.finishedAt~=self.lastResult then self.lastResult=result.finishedAt;self.c.ui:notify(result.message or "Station complete",true) end
 end
end
function M:confirm()
 local a=self.active;if not a then return end
 local focused=GuiService.SelectedObject;if focused and focused:GetAttribute("MiniCancel") then self:cancel();return end
 if a.kind=="Blacksmith" then self:node(0)
 else
  local selected=GuiService.SelectedObject;local index=selected and selected:GetAttribute("MiniNode")
  self:node(index or self.selectedNode)
 end
end
function M:node(index)
 local a=self.active;if not a then return end
 if os.clock()-(self.lastSent or -100)<.13 then return end
 if a.kind=="Blacksmith" then if a.struck then return end;index=0
 elseif a.kind=="Mining" then if a.attempted then return end
 elseif self:now()<(a.displayUntil or 0) then return end
 self.lastSent=os.clock();self.selectedNode=math.max(1,index)
 self.c.action("miniInput",{sessionID=a.id,input=index})
end
function M:cancel() if self.active then self.c.action("miniCancel",{sessionID=self.active.id}) end end
function M:update(_dt)
 if not self.active then return end
 local a=self.active;local now=self:now();local smith=a.kind=="Blacksmith"
 local size=workspace.CurrentCamera.ViewportSize;self.scale.Scale=math.clamp(math.min(size.X/760,size.Y/560),.6,1)
 self.title.Text=({Blacksmith="THE BLACKSMITH",Mining="THE MINE",CoreCharging="CORE CHARGING"})[a.kind] or a.kind
 self.round.Text="ROUND "..(a.round or 1).." / "..(a.rounds or 3).."    •    SCORE "..(a.score or 0).."    •    "..math.max(0,math.ceil((a.deadline or now)-now)).."s"
 self.bar.Visible=smith;self.strike.Visible=smith
 for _,b in ipairs(self.nodes) do b.Visible=not smith end
 if smith then
  local phase=((now-(a.strikeStarted or a.roundStart))/(a.period or 1.8))%1;local position=phase<.5 and phase*2 or (1-phase)*2
  self.needle.Position=UDim2.fromScale(position,.5);self.zone.Size=UDim2.fromScale(a.zoneWidth or .3,1);self.zone.Position=UDim2.fromScale((a.targetCenter or .5)-(a.zoneWidth or .3)*.5,0)
  self.instruction.Text="Strike when the gold marker enters the green zone.\nFive strikes, one attempt each. Up to +25% damage for 20s."
  self.strike.Text=(a.struck and "WAIT FOR NEXT STRIKE" or "STRIKE · "..(self.gamepad and "A" or "E / SPACE"));self.strike.AutoButtonColor=not a.struck
  self.feedback.Text=a.struck and (a.outcome and "Clean strike!" or "Missed. Watch the next window.") or "Server checks each strike against its own timing window."
 else
  local playback=a.kind=="CoreCharging" and now<(a.displayUntil or 0)
  local highlighted=nil
  if a.kind=="Mining" then if now<=(a.targetUntil or 0) and not a.attempted then highlighted=a.target end
   self.instruction.Text="Activate the glowing ore before it fades.\nOne attempt per round. Wrong or late choices lose a point."
   self.feedback.Text=a.attempted and (a.outcome and "Ore collected!" or "Wrong or late node.") or "Use "..(self.gamepad and "D-pad ↑ → ↓ ←" or "keys 1 2 3 4")..". Up to $100."
  else
   if playback then
    local index=math.floor((now-a.roundStart)/(a.playbackInterval or .45))+1;highlighted=self.sequence and self.sequence[index]
   end
   self.instruction.Text=playback and "Watch the energy nodes. Remember their order.\nWait until playback finishes, then repeat the sequence." or "Repeat the remembered sequence.\nUse "..(self.gamepad and "D-pad ↑ → ↓ ←" or "keys 1 2 3 4")..". Longer sequences grant a larger core shield."
   self.feedback.Text=playback and "WATCH" or "YOUR TURN · Step "..(a.inputIndex or 1).." · up to 15 shield HP"
  end
  for i,b in ipairs(self.nodes) do
   b.BackgroundColor3=i==highlighted and colors.accent or Color3.fromRGB(47,65,69)
   b.TextColor3=i==highlighted and colors.bg or colors.text;b.Text=(self.gamepad and ({"↑","→","↓","←"})[i] or tostring(i)).."\n"..({"SUN","MOON","STAR","FLAME"})[i]
  end
 end
end
return M
