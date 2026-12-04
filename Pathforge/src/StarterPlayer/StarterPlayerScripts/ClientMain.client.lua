local Players=game:GetService("Players");local RS=game:GetService("ReplicatedStorage");local RunService=game:GetService("RunService")
local player=Players.LocalPlayer;local Shared=RS:WaitForChild("Shared");local Remotes=RS:WaitForChild("Remotes")
local config=require(Shared:WaitForChild("Config"));local defs=require(Shared:WaitForChild("TowerDefinitions"));local statDefs=require(Shared:WaitForChild("StatDefinitions"))
local Action=Remotes:WaitForChild("Action");local State=Remotes:WaitForChild("State");local Feedback=Remotes:WaitForChild("Feedback");local Effects=Remotes:WaitForChild("Effects")
local Camera=require(script.Parent:WaitForChild("CameraController"));local UI=require(script.Parent:WaitForChild("UIController"));local Visual=require(script.Parent:WaitForChild("VisualController"));local Building=require(script.Parent:WaitForChild("BuildingController"))
local c={config=config,defs=defs,rules=require(Shared:WaitForChild("PlacementRules")),state=nil,revision=0,selection=nil}
c.camera=Camera.new(config);c.visual=Visual.new(config)
c.action=function(action,payload) Action:FireServer(action,payload) end
c.select=function(selection) c.selection=selection;if c.state then c.ui:renderSelection(c.state,selection);c.visual:updateState(c.state,selection) end end
c.ui=UI.new(player,defs,config,{
 action=c.action,mode=function(mode) c.building:setMode(mode) end,
 path=function() c.visual.pathOn=not c.visual.pathOn;c.ui.pathButton.Text=c.visual.pathOn and "Route preview: ON" or "Route preview: OFF";if c.state then c.visual:updateState(c.state,c.selection) end end,
 stats=function(kind) local names={};for name in pairs(defs[kind]) do if statDefs[name] then table.insert(names,name) end end;table.sort(names);return names end,
})
c.building=Building.new(c)
State.OnClientEvent:Connect(function(state)
 local reset=c.state and state.wave<c.state.wave
 c.state=state;c.revision+=1
 if reset then c.select(nil);c.building:setMode(nil) end
 c.ui:update(state,c.selection);c.visual:updateState(state,c.selection)
 if state.ownerID~=player.UserId then c.ui.phaseHint.Text="SPECTATING · The first player controls this match." end
end)
Feedback.OnClientEvent:Connect(function(ok,message) if not ok then c.ui:notify(message,false) end end)
Effects.OnClientEvent:Connect(function(effects) c.visual:effects(effects) end)
RunService.RenderStepped:Connect(function(dt)
 c.camera:update(math.min(dt,.1));c.building:update(dt);c.visual:update(dt)
 -- Desktop-first responsive scale. Touch-specific controls are deferred.
 local size=workspace.CurrentCamera.ViewportSize;c.ui.scale.Scale=math.clamp(math.min(size.X/1440,size.Y/900),.55,1.15)
end)
