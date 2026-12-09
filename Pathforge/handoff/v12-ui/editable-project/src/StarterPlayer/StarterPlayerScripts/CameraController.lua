-- Default Roblox character camera and movement remain owned by PlayerModule.
-- Commander mode keeps the avatar in place; the server also anchors it authoritatively.
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local Camera={};Camera.__index=Camera
function Camera.new(config,player)
 local self=setmetatable({config=config,player=player or Players.LocalPlayer,mode="Character",center=Vector3.zero,zoom=config.Camera.DefaultZoom,yaw=0,pitch=.85,pan=Vector2.zero,orbit=Vector2.zero,middle=false,gamepad=false},Camera)
 task.spawn(function()
  local scripts=self.player:WaitForChild("PlayerScripts");local module=scripts:WaitForChild("PlayerModule")
  self.controls=require(module):GetControls()
  if self.mode=="Commander" or self.uiBlocked then self.controls:Disable() end
 end)
 self.player.CharacterAdded:Connect(function(character)
  local humanoid=character:WaitForChild("Humanoid")
  if self.mode=="Character" then workspace.CurrentCamera.CameraSubject=humanoid;workspace.CurrentCamera.CameraType=self.uiBlocked and Enum.CameraType.Scriptable or Enum.CameraType.Custom end
 end)
 UIS.InputChanged:Connect(function(input,processed)
  if self.mode~="Commander" or self.uiBlocked then return end
  if input.UserInputType==Enum.UserInputType.MouseWheel and not processed then self:zoomBy(-input.Position.Z*8) end
  if input.UserInputType==Enum.UserInputType.MouseMovement and self.middle then
   if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then self.yaw-=input.Delta.X*.006;self.pitch=math.clamp(self.pitch+input.Delta.Y*.004,.4,1.4)
   else
    local right=Vector3.new(math.cos(self.yaw),0,-math.sin(self.yaw));local forward=Vector3.new(math.sin(self.yaw),0,math.cos(self.yaw))
    self.center+=(-right*input.Delta.X-forward*input.Delta.Y)*self.zoom*.0018
   end
  end
 end)
 UIS.InputBegan:Connect(function(input,processed) if not processed and not self.uiBlocked and input.UserInputType==Enum.UserInputType.MouseButton3 then self.middle=true end end)
 UIS.InputEnded:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton3 then self.middle=false end end)
 self:setMode("Character")
 return self
end
function Camera:setMode(mode)
 if mode~="Character" and mode~="Commander" then return end
 self.mode=mode;local camera=workspace.CurrentCamera
 local humanoid=self.player.Character and self.player.Character:FindFirstChildOfClass("Humanoid")
 if mode=="Commander" then
  if self.controls then self.controls:Disable() end
  if humanoid then humanoid:Move(Vector3.zero,false) end
  camera.CameraType=Enum.CameraType.Scriptable
 else
  self.pan=Vector2.zero;self.orbit=Vector2.zero;self.middle=false
  camera.CameraType=self.uiBlocked and Enum.CameraType.Scriptable or Enum.CameraType.Custom;if humanoid then camera.CameraSubject=humanoid end
  if self.controls and not self.uiBlocked then self.controls:Enable() end
 end
end
function Camera:setUIBlocked(on)
 if self.uiBlocked==on then return end
 self.uiBlocked=on;self.pan=Vector2.zero;self.orbit=Vector2.zero;self.middle=false
 if on then
  if self.controls then self.controls:Disable() end
  workspace.CurrentCamera.CameraType=Enum.CameraType.Scriptable
 else self:setMode(self.mode) end
end
function Camera:zoomBy(delta) self.zoom=math.clamp(self.zoom+delta,self.config.Camera.MinZoom,self.config.Camera.MaxZoom) end
function Camera:toggle() self:setMode(self.mode=="Character" and "Commander" or "Character");return self.mode end
function Camera:update(dt)
 if self.mode~="Commander" then return end
 local right=Vector3.new(math.cos(self.yaw),0,-math.sin(self.yaw));local forward=Vector3.new(math.sin(self.yaw),0,math.cos(self.yaw))
 if not self.uiBlocked then self.center+=(right*self.pan.X-forward*self.pan.Y)*self.config.Camera.Speed*dt end
 if not self.uiBlocked then self.yaw-=self.orbit.X*dt*1.6;self.pitch=math.clamp(self.pitch+self.orbit.Y*dt,.4,1.4) end
 local limit=self.config.GridSize*self.config.CellSize*.65
 self.center=Vector3.new(math.clamp(self.center.X,-limit,limit),0,math.clamp(self.center.Z,-limit,limit))
 local y=self.zoom*math.sin(self.pitch);local distance=self.zoom*math.cos(self.pitch)
 local position=self.center+Vector3.new(math.sin(self.yaw)*distance,y,math.cos(self.yaw)*distance)
 local camera=workspace.CurrentCamera;camera.CameraType=Enum.CameraType.Scriptable;camera.CFrame=CFrame.lookAt(position,self.center);camera.FieldOfView=50
 local humanoid=self.player.Character and self.player.Character:FindFirstChildOfClass("Humanoid")
 if humanoid then humanoid:Move(Vector3.zero,false) end
end
function Camera:cell()
 local camera=workspace.CurrentCamera;local ray
 if self.gamepad then local size=camera.ViewportSize;ray=camera:ViewportPointToRay(size.X*.5,size.Y*.5)
 else local mouse=UIS:GetMouseLocation();ray=camera:ScreenPointToRay(mouse.X,mouse.Y) end
 if ray.Direction.Y>=-.001 then return nil end
 local distance=-ray.Origin.Y/ray.Direction.Y;if distance<0 then return nil end
 local p=ray.Origin+ray.Direction*distance;local c=self.config
 return math.floor(p.X/c.CellSize+c.GridSize/2)+1,math.floor(p.Z/c.CellSize+c.GridSize/2)+1
end
return Camera
