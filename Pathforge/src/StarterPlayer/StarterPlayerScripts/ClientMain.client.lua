local Players=game:GetService("Players");local RS=game:GetService("ReplicatedStorage");local RunService=game:GetService("RunService")
local GuiService=game:GetService("GuiService");local Prompts=game:GetService("ProximityPromptService")
local player=Players.LocalPlayer;local Shared=RS:WaitForChild("Shared");local Remotes=RS:WaitForChild("Remotes")
local config=require(Shared:WaitForChild("Config"));local defs=require(Shared:WaitForChild("TowerDefinitions"));local statDefs=require(Shared:WaitForChild("StatDefinitions"))
local Action=Remotes:WaitForChild("Action");local State=Remotes:WaitForChild("State");local Feedback=Remotes:WaitForChild("Feedback");local Effects=Remotes:WaitForChild("Effects")
local Camera=require(script.Parent:WaitForChild("CameraController"));local UI=require(script.Parent:WaitForChild("UIController"));local Visual=require(script.Parent:WaitForChild("VisualController"));local Building=require(script.Parent:WaitForChild("BuildingController"))
local Input=require(script.Parent:WaitForChild("InputController"));local Mini=require(script.Parent:WaitForChild("MiniGameController"))
local Art=require(script.Parent:WaitForChild("ArtController"))
local c={player=player,config=config,defs=defs,rules=require(Shared:WaitForChild("PlacementRules")),state=nil,revision=0,selection=nil,repairing=nil,repairClock=0,cameraPendingUntil=0}
c.camera=Camera.new(config,player);c.visual=Visual.new(config);c.art=Art.new()
c.action=function(action,payload) Action:FireServer(action,payload or {}) end
c.repairHold=function(tower,on)
 if on and tower then
  c.repairing={x=tower.x,z=tower.z};c.repairClock=0;c.action("repairHold",{x=tower.x,z=tower.z,active=true})
 else
  c.repairing=nil;c.action("repairHold",{active=false})
 end
 if c.ui then c.ui:setRepairing(c.repairing~=nil) end
end
c.select=function(selection)
 if c.repairing then c.repairHold(nil,false) end
 c.selection=selection
 if c.state then
  c.ui:renderSelection(c.state,selection);c.visual:updateState(c.state,selection)
  if c.camera.gamepad and c.ui.selected.Visible then GuiService.SelectedObject=c.ui.selected:FindFirstChildWhichIsA("TextButton",true) end
 end
end
c.toggleCamera=function()
 c.repairHold(nil,false);c.building:endPlace();c.cameraPendingUntil=os.clock()+1
 local mode=c.camera:toggle();c.ui:setCameraMode(mode);c.action("camera",{mode=mode});c.action("sprint",{active=false})
 if c.mini.active and c.camera.controls then c.camera.controls:Disable() end
end
c.ui=UI.new(player,defs,config,{
 action=c.action,mode=function(mode) c.building:setMode(mode) end,
 path=function() c.visual.pathOn=not c.visual.pathOn;c.ui.pathButton.Text=c.visual.pathOn and "Route preview: ON" or "Route preview: OFF";if c.state then c.visual:updateState(c.state,c.selection) end end,
 stats=function(kind) local names={};for name in pairs(defs[kind]) do if statDefs[name] then table.insert(names,name) end end;table.sort(names);return names end,
 graphics=function() local q=c.visual:cycleQuality();c.art.quality=q;return q end,
 sound=function() return c.visual:toggleSound() end,
 camera=c.toggleCamera,rally=function() c.action("rally",{}) end,relocate=function(t) c.building:relocate(t) end,repairHold=c.repairHold,
})
c.building=Building.new(c);c.mini=Mini.new(c);c.input=Input.new(c)
c.ui:setCameraMode("Character")
local function attribute(prompt,name)
 local node=prompt
 for _=1,5 do if not node then break end;local value=node:GetAttribute(name);if value~=nil then return value end;node=node.Parent end
 return nil
end
Prompts.PromptTriggered:Connect(function(prompt,triggeringPlayer)
 if triggeringPlayer and triggeringPlayer~=player then return end
 if c.mini.active then return end
 local station=attribute(prompt,"Station")
 if station then c.action("miniStart",{kind=station});return end
 local x,z=attribute(prompt,"GridX"),attribute(prompt,"GridZ")
 if type(x)=="number" and type(z)=="number" then c.building:setMode(nil);c.select({x=x,z=z}) end
end)
player.CharacterAdded:Connect(function()
 c.repairHold(nil,false);c.cameraPendingUntil=os.clock()+1;c.camera:setMode("Character");c.ui:setCameraMode("Character");c.action("camera",{mode="Character"})
end)
State.OnClientEvent:Connect(function(state)
 local reset=c.state and (state.wave<c.state.wave or ((c.state.phase=="Victory" or c.state.phase=="Defeat") and state.phase=="Preparation"))
 c.state=state;c.revision+=1
 if reset then c.select(nil);c.building:setMode(nil);c.ui:toggleRadial(false);c.ui.choicePanel.Visible=false;c.repairHold(nil,false) end
 local mode=state.player and state.player.cameraMode
 if state.ownerID==player.UserId and mode and mode~=c.camera.mode and os.clock()>c.cameraPendingUntil then c.camera:setMode(mode) end
 c.ui:setCameraMode(c.camera.mode);c.ui:update(state,c.selection);c.visual:updateState(state,c.selection)
 if state.ownerID==player.UserId then c.mini:sync(state) else c.mini:sync({time=state.time,minigames={}}) end
 if state.phase~="Combat" and c.repairing then c.repairHold(nil,false) end
 if state.ownerID~=player.UserId then c.ui.phaseHint.Text="SPECTATING · The first player controls this match." end
end)
Feedback.OnClientEvent:Connect(function(ok,message)
 if not ok then c.ui:notify(message,false)
  if c.repairing then c.repairHold(nil,false) end
 elseif c.mini.active and message and message~="Done" then c.mini.feedback.Text=message end
end)
Effects.OnClientEvent:Connect(function(effects) c.visual:effects(effects);c.art:effects(effects) end)
RunService.RenderStepped:Connect(function(dt)
 local delta=math.min(dt,.1);c.input:update(delta);c.camera:update(delta);c.building:update(delta);c.visual:update(delta);c.art:update(delta,c.building.mode~=nil);c.mini:update(delta)
 if c.repairing then
  c.repairClock+=dt
  if c.ui.radialOpen or c.mini.active then c.repairHold(nil,false)
  elseif c.repairClock>=.3 then c.repairClock=0;c.action("repairHold",{x=c.repairing.x,z=c.repairing.z,active=true}) end
 end
 -- HUD density follows viewport; gamepad cursor is a screen-centre aiming reticle.
 local size=workspace.CurrentCamera.ViewportSize;c.ui.scale.Scale=math.clamp(math.min(size.X/1280,size.Y/760),.55,1.1)
end)
c.action("camera",{mode="Character"})
