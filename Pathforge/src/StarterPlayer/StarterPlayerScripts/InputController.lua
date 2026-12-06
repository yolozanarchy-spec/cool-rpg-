-- Central, context-aware desktop/gamepad actions. Default Roblox character controls
-- receive inputs when no commander, radial, or mini-game context consumes them.
local CAS=game:GetService("ContextActionService")
local UIS=game:GetService("UserInputService")
local Gui=game:GetService("GuiService")
local StarterGui=game:GetService("StarterGui")
local I={};I.__index=I
local Sink=Enum.ContextActionResult.Sink;local Pass=Enum.ContextActionResult.Pass
function I.new(c)
 local self=setmetatable({c=c,keys={},stick=Vector2.zero,orbit=Vector2.zero,connections={}},I)
 pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false) end) -- Tab is the documented camera switch.
 local function bind(name,inputs,handler)
  CAS:BindActionAtPriority("Pathforge_"..name,function(_,state,input)
   if UIS:GetFocusedTextBox() then return Pass end
   if c.lobby and c.lobby:isModal() then
    if name=="UIFocus" then if state==Enum.UserInputState.Begin then c.lobby:focus() end;return Sink end
    if name=="Cancel" and state==Enum.UserInputState.Begin then c.lobby:cancel();return Sink end
    if name=="CommanderMovement" or name=="Sprint" or name=="Camera" or name=="Radial" or name=="Repair" or name=="Rally" then return Sink end
    return Pass
   end
   if c.matchRole~="Defender" then
    if name=="UIFocus" then if state==Enum.UserInputState.Begin and c.lobby then c.lobby:focus() end;return Sink end
    if name=="Cancel" and state==Enum.UserInputState.Begin and c.lobby and c.lobby:cancel() then return Sink end
    if name~="CommanderMovement" and name~="Sprint" and not (name=="Camera" and c.matchRole=="Attacker") then return Pass end
   end
   return handler(state,input)
  end,false,3000,table.unpack(inputs))
 end
 bind("BuildMode",{Enum.KeyCode.B},function(state)
  if state==Enum.UserInputState.Begin and c.state then c.action("buildMode",{active=not c.state.buildMode}) end;return Sink
 end)
 bind("Camera",{Enum.KeyCode.Tab,Enum.KeyCode.ButtonY},function(state)
  if state==Enum.UserInputState.Begin then c.toggleCamera() end;return Sink
 end)
 bind("Radial",{Enum.KeyCode.Q,Enum.KeyCode.ButtonL1},function(state)
  if c.mini.active then return Sink end
  if state==Enum.UserInputState.Begin then if not c.state or not c.state.buildMode then c.action("buildMode",{active=true}) end;c.ui:toggleRadial();c.building:endPlace() end;return Sink
 end)
 bind("Cancel",{Enum.KeyCode.Escape,Enum.KeyCode.ButtonB,Enum.UserInputType.MouseButton2},function(state,input)
  if input.UserInputType==Enum.UserInputType.MouseButton2 and c.camera.mode=="Character" and not c.building.mode and not c.mini.active and not c.ui.radialOpen then return Pass end
  if state==Enum.UserInputState.Begin then
   if c.ui.choicePanel.Visible then c.ui.choicePanel.Visible=false;Gui.SelectedObject=nil
   elseif c.mini.active then c.mini:cancel()
   elseif c.ui.radialOpen then c.ui:toggleRadial(false)
   else c.building:cancel();c.repairHold(nil,false);Gui.SelectedObject=nil end
  end
  return Sink
 end)
 bind("Place",{Enum.UserInputType.MouseButton1,Enum.KeyCode.ButtonR2},function(state,input)
  if c.mini.active or c.ui.radialOpen or c.ui.choicePanel.Visible then return input.UserInputType==Enum.UserInputType.MouseButton1 and Pass or Sink end
  if input.UserInputType==Enum.UserInputType.MouseButton1 and c.building:overUI() then return Pass end
  if input.KeyCode==Enum.KeyCode.ButtonR2 and Gui.SelectedObject then return Pass end
  if state==Enum.UserInputState.Begin then c.building:beginPlace() elseif state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel then c.building:endPlace() end
  return Sink
 end)
 bind("Rotate",{Enum.KeyCode.R,Enum.KeyCode.ButtonR1},function(state)
  if c.mini.active then return Sink end
  if state==Enum.UserInputState.Begin then c.building:rotate() end;return Sink
 end)
 bind("Sprint",{Enum.KeyCode.LeftShift,Enum.KeyCode.ButtonL3},function(state)
  if state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel then c.action("sprint",{active=false});return Pass end
  if c.camera.mode~="Character" or c.mini.active then return Pass end
  if state==Enum.UserInputState.Begin then c.action("sprint",{active=true}) elseif state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel then c.action("sprint",{active=false}) end
  return Pass
 end)
 bind("Repair",{Enum.KeyCode.T,Enum.KeyCode.ButtonL2},function(state)
  if c.mini.active or c.ui.radialOpen then return Sink end
  if state==Enum.UserInputState.Begin then c.repairHold(c.selection,true) elseif state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel then c.repairHold(nil,false) end
  return Sink
 end)
 bind("Rally",{Enum.KeyCode.F},function(state) if state==Enum.UserInputState.Begin then c.action("rally",{}) end;return Sink end)
 bind("Confirm",{Enum.KeyCode.ButtonA,Enum.KeyCode.ButtonX,Enum.KeyCode.E,Enum.KeyCode.Space},function(state,input)
  if c.ui.choicePanel.Visible then return Pass end
  if c.ui.radialOpen then if state==Enum.UserInputState.Begin then c.ui:radialConfirm() end;return Sink end
  if c.mini.active then if state==Enum.UserInputState.Begin then c.mini:confirm() end;return Sink end
  return Pass -- A jumps and E/X use standard ProximityPrompts in character mode.
 end)
 bind("MiniNodes",{Enum.KeyCode.One,Enum.KeyCode.Two,Enum.KeyCode.Three,Enum.KeyCode.Four,Enum.KeyCode.Five,Enum.KeyCode.Six,Enum.KeyCode.Seven,Enum.KeyCode.DPadUp,Enum.KeyCode.DPadRight,Enum.KeyCode.DPadDown,Enum.KeyCode.DPadLeft},function(state,input)
  local keys={Enum.KeyCode.One,Enum.KeyCode.Two,Enum.KeyCode.Three,Enum.KeyCode.Four,Enum.KeyCode.Five,Enum.KeyCode.Six,Enum.KeyCode.Seven};local index=table.find(keys,input.KeyCode)
  local direction=({[Enum.KeyCode.DPadUp]=1,[Enum.KeyCode.DPadRight]=2,[Enum.KeyCode.DPadDown]=3,[Enum.KeyCode.DPadLeft]=4})[input.KeyCode]
  if c.mini.active then if state==Enum.UserInputState.Begin and (direction or (index and index<=4)) then c.mini:node(direction or index) end;return Sink end
  if c.ui.radialOpen then
   if state==Enum.UserInputState.Begin then
    if index then c.ui.radialIndex=index;c.ui:radialConfirm()
    else c.ui:radialCycle((direction==2 or direction==3) and 1 or -1) end
   end;return Sink
  end
  if direction then
   if c.ui.choicePanel.Visible then return Pass end
   if Gui.SelectedObject then return Pass end
   if state==Enum.UserInputState.Begin and direction==1 then c.action("rally",{});return Sink end
   if state==Enum.UserInputState.Begin and direction==3 and c.camera.mode=="Commander" then c.camera:zoomBy(c.camera.zoom>110 and -55 or 55);return Sink end
   return Pass
  end
  if state==Enum.UserInputState.Begin and index then c.building:setMode(index==7 and "Supplies" or "Slot"..index) end;return Sink
 end)
 bind("CommanderMovement",{Enum.KeyCode.W,Enum.KeyCode.A,Enum.KeyCode.S,Enum.KeyCode.D,Enum.KeyCode.Z,Enum.KeyCode.C,Enum.KeyCode.Thumbstick1,Enum.KeyCode.Thumbstick2},function(state,input)
  if input.KeyCode==Enum.KeyCode.Thumbstick1 then
   self.stick=state==Enum.UserInputState.End and Vector2.zero or Vector2.new(input.Position.X,input.Position.Y)
   if c.ui.radialOpen then if self.stick.Magnitude>.55 then c.ui:radialStep(self.stick.X,self.stick.Y) end;return Sink end
   if c.mini.active then return Sink end
   return c.camera.mode=="Commander" and Sink or Pass
  elseif input.KeyCode==Enum.KeyCode.Thumbstick2 then
   self.orbit=state==Enum.UserInputState.End and Vector2.zero or Vector2.new(input.Position.X,input.Position.Y)
   return c.camera.mode=="Commander" and Sink or Pass
  end
  if state==Enum.UserInputState.Begin then self.keys[input.KeyCode]=true elseif state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel then self.keys[input.KeyCode]=nil end
  if c.mini.active or c.ui.radialOpen then return Sink end
  return c.camera.mode=="Commander" and Sink or Pass
 end)
 bind("UIFocus",{Enum.KeyCode.ButtonSelect},function(state)
  if state==Enum.UserInputState.Begin and not c.mini.active then
   c.building:endPlace();c.repairHold(nil,false)
   if Gui.SelectedObject then Gui.SelectedObject=nil else Gui.SelectedObject=c.lobby and c.lobby.inventoryButton or c.ui.planButton end
  end
  return Sink
 end)
 bind("Debug",{Enum.KeyCode.F3},function(state) if state==Enum.UserInputState.Begin then c.ui:toggleDebug() end;return Sink end)
 local function method(inputType)
  local gamepad=inputType.Name:find("Gamepad")~=nil;c.camera.gamepad=gamepad;c.ui:setInputMethod(gamepad)
  if c.mini then c.mini:setInputMethod(gamepad) end
 end
 UIS.LastInputTypeChanged:Connect(method);method(UIS:GetLastInputType())
 return self
end
function I:update(dt)
 local c=self.c
 if c.camera.mode=="Commander" and not c.ui.radialOpen and not c.mini.active and not (c.lobby and c.lobby:isModal()) then
  local x=(self.keys[Enum.KeyCode.D] and 1 or 0)-(self.keys[Enum.KeyCode.A] and 1 or 0)
  local y=(self.keys[Enum.KeyCode.W] and 1 or 0)-(self.keys[Enum.KeyCode.S] and 1 or 0)
  local key=Vector2.new(x,y);local pan=key+(self.stick.Magnitude>.15 and self.stick or Vector2.zero)
  c.camera.pan=pan.Magnitude>1 and pan.Unit or pan
  c.camera.orbit=self.orbit.Magnitude>.15 and self.orbit or Vector2.zero
  c.camera.yaw+=((self.keys[Enum.KeyCode.Z] and 1 or 0)-(self.keys[Enum.KeyCode.C] and 1 or 0))*dt
 else c.camera.pan=Vector2.zero;c.camera.orbit=Vector2.zero end
end
return I
