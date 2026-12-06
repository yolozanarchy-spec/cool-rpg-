-- Engine prompts keep their input/range behavior; presentation sits at the screen edge.
local Service=game:GetService("ProximityPromptService")
local Style=require(script.Parent.UIStyle)
local P={};P.__index=P
function P.new(c)
 local self=setmetatable({c=c,shown={}},P)
 local gui=Instance.new("ScreenGui");gui.Name="PathforgeInteractionHint";gui.ResetOnSpawn=false;gui.DisplayOrder=31;gui.Parent=c.player:WaitForChild("PlayerGui");self.gui=gui
 local frame=Style.panel(gui,"InteractionHint",UDim2.new(0,14,1,-242),UDim2.fromOffset(250,45));frame.Visible=false;self.frame=frame
 self.text=Style.text(frame,"",UDim2.fromOffset(10,5),UDim2.new(1,-20,1,-10),12)
 -- Native custom prompts support touch through InputHoldBegin/End as well.
 local touch=Style.button(frame,"",UDim2.fromScale(0,0),UDim2.fromScale(1,1),function()
  local p=self.active;if p then p:InputHoldBegin();p:InputHoldEnd() end
 end);touch.BackgroundTransparency=1;touch.TextTransparency=1;touch.Selectable=false;self.touch=touch
 Service.PromptShown:Connect(function(prompt,inputType) if prompt.Style==Enum.ProximityPromptStyle.Custom then self.shown[prompt]=inputType end end)
 Service.PromptHidden:Connect(function(prompt) self.shown[prompt]=nil end)
 return self
end
function P:update()
 local c=self.c;local blocked=c.lobby:isModal() or c.mini.active~=nil or (c.matchRole=="Defender" and c.building.mode~=nil)
 Service.Enabled=not blocked
 self.frame.Visible=false;self.active=nil;if blocked then return end
 for prompt,inputType in pairs(self.shown) do if prompt.Parent and prompt.Enabled then
  self.active=prompt;local key=inputType==Enum.ProximityPromptInputType.Gamepad and "X" or inputType==Enum.ProximityPromptInputType.Touch and "Tap" or "E"
  self.text.Text="["..key.."] "..prompt.ActionText..(prompt:GetAttribute("LobbyStation") and "" or " · "..prompt.ObjectText)
  self.frame.Visible=true;break
 end end
end
return P
