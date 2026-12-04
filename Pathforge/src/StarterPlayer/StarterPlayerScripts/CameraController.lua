local UIS=game:GetService("UserInputService")
local Camera={};Camera.__index=Camera
function Camera.new(config)
 local self=setmetatable({config=config,center=Vector3.zero,zoom=config.Camera.DefaultZoom,middle=false},Camera)
 workspace.CurrentCamera.CameraType=Enum.CameraType.Scriptable
 UIS.InputBegan:Connect(function(i,processed) if not processed and i.UserInputType==Enum.UserInputType.MouseButton3 then self.middle=true end end)
 UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton3 then self.middle=false end end)
 UIS.InputChanged:Connect(function(i,processed)
  if i.UserInputType==Enum.UserInputType.MouseWheel and not processed then self.zoom=math.clamp(self.zoom-i.Position.Z*8,config.Camera.MinZoom,config.Camera.MaxZoom) end
  if i.UserInputType==Enum.UserInputType.MouseMovement and self.middle then self.center+=Vector3.new(-i.Delta.X,0,-i.Delta.Y)*self.zoom*.0018 end
 end)
 return self
end
function Camera:update(dt)
 local dir=Vector3.zero
 if not UIS:GetFocusedTextBox() then
  if UIS:IsKeyDown(Enum.KeyCode[self.config.Controls.Forward]) then dir+=Vector3.new(0,0,-1) end
  if UIS:IsKeyDown(Enum.KeyCode[self.config.Controls.Back]) then dir+=Vector3.new(0,0,1) end
  if UIS:IsKeyDown(Enum.KeyCode[self.config.Controls.Left]) then dir+=Vector3.new(-1,0,0) end
  if UIS:IsKeyDown(Enum.KeyCode[self.config.Controls.Right]) then dir+=Vector3.new(1,0,0) end
 end
 if dir.Magnitude>0 then self.center+=dir.Unit*self.config.Camera.Speed*dt end
 local limit=self.config.GridSize*self.config.CellSize*.6
 self.center=Vector3.new(math.clamp(self.center.X,-limit,limit),0,math.clamp(self.center.Z,-limit,limit))
 local camera=workspace.CurrentCamera;camera.CameraType=Enum.CameraType.Scriptable
 camera.CFrame=CFrame.lookAt(self.center+Vector3.new(0,self.zoom,self.zoom*.65),self.center);camera.FieldOfView=50
end
function Camera:cell()
 local mouse=UIS:GetMouseLocation();local ray=workspace.CurrentCamera:ScreenPointToRay(mouse.X,mouse.Y)
 if ray.Direction.Y>=-.001 then return nil end
 local t=-ray.Origin.Y/ray.Direction.Y;if t<0 then return nil end
 local p=ray.Origin+ray.Direction*t;local c=self.config
 return math.floor(p.X/c.CellSize+c.GridSize/2)+1,math.floor(p.Z/c.CellSize+c.GridSize/2)+1
end
return Camera
