-- Compact HUD; all actionable controls use selectable Roblox GuiButtons.
local GuiService=game:GetService("GuiService")
local Portrait=require(script.Parent.PortraitController)
local Style=require(script.Parent.UIStyle)
local Icons=require(script.Parent.KenneyUI)
local Supplies=require(game:GetService("ReplicatedStorage").Shared.BuildingDefinitions)
local Mutations=require(game:GetService("ReplicatedStorage").Shared.MutationDefinitions)
local Perks=require(game:GetService("ReplicatedStorage").Shared.MilestoneDefinitions)
local UI={};UI.__index=UI
local flat=Style.colors;local C={bg=flat.background,panel=flat.surface,line=flat.line,text=flat.text,muted=flat.muted,accent=flat.accent,gold=flat.text,danger=Color3.fromRGB(238,161,156)}
local order={"Slot1","Slot2","Slot3","Slot4","Slot5","Slot6","Supplies"}
local glyph={Brawler="✊",Sniper="⌖",Summoner="✧",Banker="$",Engineer="⚒",Wall="▦"}
local function corner(o,r) local v=Instance.new("UICorner");v.CornerRadius=UDim.new(0,r or 4);v.Parent=o end
local function frame(parent,name,p,s,color)
 local f=Instance.new("Frame");f.Name=name;f.Position=p;f.Size=s;f.BackgroundColor3=color or C.panel;f.BackgroundTransparency=0;f.BorderSizePixel=0;f.Parent=parent;corner(f)
 local stroke=Instance.new("UIStroke");stroke.Color=C.line;stroke.Transparency=.4;stroke.Parent=f;return f
end
local function text(parent,value,p,s,size,color)
 local t=Instance.new("TextLabel");t.BackgroundTransparency=1;t.Position=p;t.Size=s;t.Text=value;t.TextColor3=color or C.text;t.Font=Enum.Font.GothamMedium;t.TextSize=size or 12;t.TextXAlignment=Enum.TextXAlignment.Left;t.TextWrapped=true;t.Parent=parent;return t
end
local function button(parent,value,p,s,fn,color)
 local b=Instance.new("TextButton");b.Position=p;b.Size=s;b.Text=value;b.BackgroundColor3=color or flat.button;b.BorderSizePixel=0;b.TextColor3=C.text;b.Font=Enum.Font.GothamBold;b.TextSize=11;b.TextWrapped=true;b.Selectable=true;b.AutoButtonColor=true;b.Parent=parent;corner(b,5)
 b.Activated:Connect(fn)
 local icon=Icons.forLabel(value);if icon and (s.X.Scale>0 or s.X.Offset>=100) then Icons.add(b,icon) end
 return b
end
local function clearGui(f) for _,v in ipairs(f:GetChildren()) do if v:IsA("GuiObject") then v:Destroy() end end end
local function enabled(b,on) b.Active=on;b.Selectable=on;b.AutoButtonColor=on;b.TextTransparency=on and 0 or .5 end
local function fmt(v) return math.abs(v)>=100 and string.format("%.0f",v) or string.format("%.1f",v) end
local function meter(parent,name,y,color)
 local f=frame(parent,name,UDim2.fromOffset(14,y),UDim2.new(1,-28,0,4),C.line)
 local fill=Instance.new("Frame");fill.Size=UDim2.fromScale(0,1);fill.BackgroundColor3=color;fill.BorderSizePixel=0;fill.Parent=f;corner(fill,3);return fill
end
function UI.new(player,defs,config,cb)
 local self=setmetatable({player=player,defs=defs,config=config,cb=cb,cameraMode="Character",gamepad=false,radialOpen=false,radialIndex=1,repairing=false},UI)
 local gui=Instance.new("ScreenGui");gui.Name="PathforgeHUD";gui.ResetOnSpawn=false;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;gui.Parent=player:WaitForChild("PlayerGui");self.gui=gui
 local scale=Instance.new("UIScale");scale.Parent=gui;self.scale=scale
 local top=frame(gui,"Header",UDim2.fromOffset(12,10),UDim2.new(1,-24,0,58),C.bg)
 text(top,"PATHFORGE",UDim2.fromOffset(14,7),UDim2.fromOffset(210,24),19)
 self.phase=text(top,"PREPARATION",UDim2.fromOffset(15,34),UDim2.fromOffset(205,15),9,C.accent)
 self.hud=text(top,"Connecting…",UDim2.fromOffset(230,7),UDim2.new(1,-430,0,24),14,C.gold)
 self.buffText=text(top,"",UDim2.fromOffset(230,33),UDim2.new(1,-430,0,17),10,C.muted)
 self.cameraButton=button(top,"Character · Tab / Y",UDim2.new(1,-185,0,10),UDim2.fromOffset(171,35),function() if cb.camera then cb.camera() end end)
 self.progress=meter(top,"WaveProgress",56,C.accent)
 local shortcuts=frame(gui,"FieldMenu",UDim2.fromOffset(12,80),UDim2.fromOffset(184,35),C.bg)
 self.planButton=button(shortcuts,"Plan",UDim2.fromOffset(4,4),UDim2.fromOffset(56,27),function() self:togglePlanning() end)
 button(shortcuts,"Help",UDim2.fromOffset(64,4),UDim2.fromOffset(55,27),function() self.help.Visible=not self.help.Visible end)
 button(shortcuts,"Debug",UDim2.fromOffset(123,4),UDim2.fromOffset(57,27),function() self:toggleDebug() end)
 self.planning=frame(gui,"Preparation",UDim2.fromOffset(12,125),UDim2.fromOffset(246,341));self.planning.Visible=false
 text(self.planning,"BATTLEFIELD PLAN",UDim2.fromOffset(14,9),UDim2.fromOffset(220,22),12,C.gold)
 self.phaseHint=text(self.planning,"",UDim2.fromOffset(14,36),UDim2.fromOffset(218,47),10,C.muted)
 self.spawnButton=button(self.planning,"Choose any entry",UDim2.fromOffset(12,90),UDim2.fromOffset(98,29),function() cb.mode("Spawn") end)
 self.goalButton=button(self.planning,"Place core",UDim2.fromOffset(118,90),UDim2.fromOffset(96,29),function() cb.mode("Goal") end)
 self.entryButtons={};for i=1,4 do self.entryButtons[i]=button(self.planning,"Entry "..i,UDim2.fromOffset(12+(i-1)%2*115,130+math.floor((i-1)/2)*32),UDim2.fromOffset(108,27),function() local p=self.state and self.state.entryChoices and self.state.entryChoices[i];if p then cb.action("entryChoice",{x=p.x,z=p.z}) end end) end
 self.randomEntry=button(self.planning,"RANDOM FROM POOL",UDim2.fromOffset(12,198),UDim2.fromOffset(222,27),function() cb.action("entryChoice",{random=true}) end)
 self.boundaryTitle=text(self.planning,"BLOCK ONE BOUNDARY",UDim2.fromOffset(14,319),UDim2.fromOffset(218,18),9,C.muted)
 self.boundaries={};for i,side in ipairs({"North","East","South","West"}) do self.boundaries[side]=button(self.planning,side,UDim2.fromOffset(12+(i-1)*56,253),UDim2.fromOffset(47,28),function() cb.action("boundary",{side=side}) end) end
 self.pathButton=button(self.planning,"ALL PORTAL ROUTES: ON",UDim2.fromOffset(12,290),UDim2.fromOffset(222,24),function() cb.path() end)
 self.freeLabel=text(self.planning,"",UDim2.fromOffset(14,319),UDim2.fromOffset(218,18),10,C.accent)
 self.help=frame(gui,"Help",UDim2.fromOffset(12,125),UDim2.fromOffset(248,252));self.help.Visible=false
 text(self.help,"FIELD CONTROLS",UDim2.fromOffset(14,10),UDim2.fromOffset(220,22),12,C.gold)
 self.helpText=text(self.help,"",UDim2.fromOffset(14,42),UDim2.fromOffset(220,195),11,C.muted);self.helpText.TextYAlignment=Enum.TextYAlignment.Top
 self.debug=frame(gui,"NavigationInspector",UDim2.fromOffset(250,80),UDim2.fromOffset(340,230));self.debug.Visible=false
 self.debugText=text(self.debug,"",UDim2.fromOffset(14,12),UDim2.new(1,-28,1,-24),10,C.accent);self.debugText.TextYAlignment=Enum.TextYAlignment.Top
 local mini=frame(gui,"Minimap",UDim2.new(1,-178,0,80),UDim2.fromOffset(166,180),C.bg);self.minimap=mini
 text(mini,"BATTLEFIELD",UDim2.fromOffset(10,5),UDim2.fromOffset(145,17),9,C.muted)
 self.mapDots=Instance.new("Frame");self.mapDots.Position=UDim2.fromOffset(9,29);self.mapDots.Size=UDim2.fromOffset(148,142);self.mapDots.BackgroundColor3=Color3.fromRGB(39,57,49);self.mapDots.BorderSizePixel=0;self.mapDots.ClipsDescendants=true;self.mapDots.Parent=mini
 self.selected=frame(gui,"TowerInspection",UDim2.new(1,-284,0,80),UDim2.fromOffset(272,516));self.selected.Visible=false
 local hotbar=frame(gui,"UnitCards",UDim2.new(.5,-357,1,-150),UDim2.fromOffset(714,140),C.bg);self.bottom=hotbar
 hotbar.BackgroundTransparency=1
 self.currency=text(gui,"$0",UDim2.new(.5,-160,1,-187),UDim2.fromOffset(320,30),24,Color3.fromRGB(255,196,65));self.currency.TextXAlignment=Enum.TextXAlignment.Center;self.currency.TextStrokeTransparency=.2
 self.purchase={};self.cardLevels={};self.cardRoles={};self.portraits={};self.hotbarBadges={}
 for i=1,6 do local key="Slot"..i
  local b=button(hotbar,"",UDim2.fromOffset((i-1)*120,0),UDim2.fromOffset(114,136),function() cb.mode(key) end,flat.surface)
  self.purchase[key]=b;b.Name="UnitCard"..i;b.TextYAlignment=Enum.TextYAlignment.Bottom;b.TextSize=12
  local border=Instance.new("UIStroke");border.Name="CardBorder";border.Color=flat.line;border.Thickness=2;border.Parent=b
  self.cardLevels[i]=text(b,"Lv.1",UDim2.fromOffset(5,2),UDim2.fromOffset(65,17),10)
  text(b,"["..i.."]",UDim2.fromOffset(78,2),UDim2.fromOffset(32,17),11)
  self.cardRoles[i]=text(b,"",UDim2.fromOffset(5,85),UDim2.fromOffset(104,14),9,C.muted)
 end
 self.buildButton=button(gui,"BUILD MODE · B",UDim2.fromOffset(210,80),UDim2.fromOffset(155,35),function() if self.state then cb.action("buildMode",{active=not self.state.buildMode}) end end,flat.button)
 self.supplyTray=frame(gui,"BuildingSupplies",UDim2.fromOffset(12,180),UDim2.fromOffset(192,265),C.bg);self.supplyTray.Visible=false
 text(self.supplyTray,"BUILDING SUPPLIES",UDim2.fromOffset(10,5),UDim2.fromOffset(175,22),12)
 self.supplyButtons={}
 for i,kind in ipairs(Supplies.Order) do local def=Supplies.Types[kind];self.supplyButtons[kind]=button(self.supplyTray,kind.." · $"..def.Cost,UDim2.fromOffset(8,32+(i-1)*45),UDim2.fromOffset(176,39),function() cb.mode(kind) end) end
 self.portalIntervalButton=button(self.planning,"PORTAL EVERY 5 WAVES",UDim2.fromOffset(12,342),UDim2.fromOffset(222,28),function() if self.state then cb.action("portalInterval",{value=self.state.portalInterval==5 and 10 or 5}) end end)
 self.planning.Size=UDim2.fromOffset(246,380);self.planning.Position=UDim2.fromOffset(218,125);self.help.Position=UDim2.fromOffset(218,125)
 self.coreTrack=frame(top,"CoreHealth",UDim2.new(.5,-300,0,1),UDim2.fromOffset(600,21),Color3.fromRGB(18,41,25))
 self.coreFill=Instance.new("Frame");self.coreFill.Size=UDim2.fromScale(1,1);self.coreFill.BackgroundColor3=Color3.fromRGB(79,184,86);self.coreFill.BorderSizePixel=0;self.coreFill.Parent=self.coreTrack;corner(self.coreFill,4)
 self.coreHP=text(self.coreTrack,"100 / 100",UDim2.fromScale(0,0),UDim2.fromScale(1,1),12);self.coreHP.TextXAlignment=Enum.TextXAlignment.Center;self.coreHP.TextStrokeTransparency=.2;self.coreHP.TextStrokeColor3=Color3.fromRGB(12,25,18)
 self.clock=text(top,"00:00",UDim2.new(1,-275,0,32),UDim2.fromOffset(80,20),13)
 self.hud.TextStrokeTransparency=.3;self.clock.TextStrokeTransparency=.3;self.phase.TextStrokeTransparency=.3
 self.hud.Position=UDim2.fromOffset(230,29);self.hud.Size=UDim2.new(1,-525,0,23);self.buffText.Visible=false;self.progress.Parent.Visible=false
 top.BackgroundTransparency=1
 local controls=frame(gui,"WaveSettings",UDim2.new(.5,-270,1,-227),UDim2.fromOffset(540,31),C.bg)
 self.autoSkipButton=button(controls,"AUTO SKIP: OFF",UDim2.fromOffset(4,3),UDim2.fromOffset(130,25),function() if self.state then cb.action("autoSkip",{active=not self.state.autoSkip}) end end)
 self.speedButton=button(controls,"SPEED: 1×",UDim2.fromOffset(138,3),UDim2.fromOffset(130,25),function() if self.state then cb.action("speed",{value=(self.state.speed or 1)%5+1}) end end)
 self.qualityButton=button(controls,"ART: HIGH",UDim2.fromOffset(272,3),UDim2.fromOffset(130,25),function()
  local q=cb.graphics();self.qualityButton.Text="ART: "..string.upper(q);for _,p in ipairs(self.portraits) do p.Visible=q~="Low" end
 end)
 self.soundButton=button(controls,"SOUND: ON",UDim2.fromOffset(406,3),UDim2.fromOffset(130,25),function() self.soundButton.Text=cb.sound() and "SOUND: ON" or "SOUND: OFF" end)
 local choice=frame(gui,"MilestoneChoices",UDim2.new(.5,-430,.5,-180),UDim2.fromOffset(860,360),C.bg);choice.Visible=false;self.choicePanel=choice
 text(choice,"FORGE A NEW DESTINY",UDim2.fromOffset(24,15),UDim2.fromOffset(612,35),21,C.gold)
 text(choice,"Choose one upgrade for this individual tower. Raw stat points remain separate.",UDim2.fromOffset(24,55),UDim2.fromOffset(612,40),12,C.muted)
 self.choiceButtons={}
 for i=1,4 do self.choiceButtons[i]=button(choice,"",UDim2.fromOffset(18+(i-1)*208,108),UDim2.fromOffset(200,180),function()
  local t=self.choiceTower;local id=t and t.perkChoices and t.perkChoices[i]
  if id then cb.action("milestone",{x=t.x,z=t.z,id=id});choice.Visible=false;GuiService.SelectedObject=nil end
 end,flat.button) end
 button(choice,"Return to battle",UDim2.fromOffset(215,309),UDim2.fromOffset(230,30),function() choice.Visible=false;GuiService.SelectedObject=nil end)
 self.start=button(gui,"START RUN",UDim2.new(.5,-160,0,77),UDim2.fromOffset(230,35),function() cb.action("start",{}) end,flat.selected)
 self.rallyButton=button(gui,"RALLY · F",UDim2.new(.5,78,0,77),UDim2.fromOffset(110,35),function() if cb.rally then cb.rally() end end,flat.button)
 self.message=text(gui,"",UDim2.new(.5,-340,1,-267),UDim2.fromOffset(680,27),11,C.text);self.message.TextXAlignment=Enum.TextXAlignment.Center;self.message.BackgroundColor3=C.bg;self.message.BackgroundTransparency=.18;corner(self.message,5)
 self.tool=text(gui,"",UDim2.new(.5,-310,0,118),UDim2.fromOffset(620,28),10,C.accent);self.tool.TextXAlignment=Enum.TextXAlignment.Center
 self.portalNotice=text(gui,"",UDim2.new(.5,-300,0,148),UDim2.fromOffset(600,24),12,Color3.fromRGB(255,195,113));self.portalNotice.TextXAlignment=Enum.TextXAlignment.Center;self.portalNotice.Visible=false
 self.reticle=text(gui,"+",UDim2.new(.5,-8,.5,-8),UDim2.fromOffset(16,16),16,C.accent);self.reticle.TextXAlignment=Enum.TextXAlignment.Center;self.reticle.Visible=false
 local radial=frame(gui,"RadialBuildMenu",UDim2.new(.5,-230,.5,-210),UDim2.fromOffset(460,420),C.bg);radial.Visible=false;self.radial=radial
 text(radial,"CHOOSE YOUR DEFENSE",UDim2.fromOffset(40,16),UDim2.fromOffset(380,30),17,C.gold).TextXAlignment=Enum.TextXAlignment.Center
 text(radial,"Stick / D-pad · A to confirm · B to cancel",UDim2.fromOffset(35,375),UDim2.fromOffset(390,23),10,C.muted).TextXAlignment=Enum.TextXAlignment.Center
 self.radialButtons={};for i,kind in ipairs(order) do
  local a=-math.pi/2+(i-1)*math.pi*2/#order;local x=230+math.cos(a)*150-53;local y=210+math.sin(a)*135-29
  self.radialButtons[i]=button(radial,kind,UDim2.fromOffset(x,y),UDim2.fromOffset(106,58),function() self.radialIndex=i;self:radialConfirm() end)
 end
 local over=frame(gui,"MatchResult",UDim2.new(.5,-220,.5,-130),UDim2.fromOffset(440,260),C.bg);over.Visible=false;self.over=over
 self.overTitle=text(over,"",UDim2.fromOffset(25,22),UDim2.fromOffset(390,48),24,C.accent);self.overTitle.TextXAlignment=Enum.TextXAlignment.Center
 self.overText=text(over,"",UDim2.fromOffset(28,82),UDim2.fromOffset(384,92),12,C.muted);self.overText.TextXAlignment=Enum.TextXAlignment.Center
 self.restartButton=button(over,"REBUILD THE BASTION",UDim2.fromOffset(40,195),UDim2.fromOffset(360,42),function() cb.action("restart",{}) end,flat.selected)
 self:setInputMethod(false);self:setMode(nil,0)
 return self
end
function UI:notify(value,ok) self.noticeUntil=os.clock()+3;self.message.Text=tostring(value or "");self.message.TextColor3=ok and C.accent or C.danger end
function UI:setCameraMode(mode) self.cameraMode=mode;self.cameraButton.Text=mode..(self.gamepad and " · Y" or " · Tab");self.reticle.Visible=self.gamepad end
function UI:setInputMethod(gamepad)
 self.gamepad=gamepad;self:setCameraMode(self.cameraMode)
 self.helpText.Text=gamepad and "LS  ·  Walk / commander pan\nRS  ·  Camera / commander rotate\nRT  ·  Place or select\nRB  ·  Rotate building\nLB  ·  Radial build menu\nX  ·  Context interaction\nY  ·  Camera mode\nL3  ·  Sprint    LT  ·  Hold repair\nD-pad Up  ·  Rally    B  ·  Cancel\nView  ·  Focus HUD menus" or "WASD  ·  Walk / commander pan\nMouse  ·  Look / select / place\nTab  ·  Character / commander\nShift  ·  Sprint\nQ  ·  Build menu   R  ·  Rotate\nE  ·  Interact   T  ·  Hold repair\nF  ·  Rally\nB  ·  Build Mode   1–6  ·  Units\n7  ·  Building supplies\nRight click / Esc  ·  Cancel"
end
function UI:setMode(mode,rotation)
 local slot=mode and tonumber(mode:match("^Slot(%d)$"));local card=slot and self.state and self.state.loadout and self.state.loadout[slot]
 local name=card and card.kind or mode
 self.mode=mode;self.tool.Text=mode and (string.upper(name).."  ·  "..tostring(rotation or 0).."°  ·  "..(self.gamepad and "RT place / RB rotate / B cancel" or "Click place / R rotate / Right click cancel")) or (self.gamepad and "RT select · X interact · LB build · Y camera" or "Click inspect · E interact · Q build · Tab camera")
 for name,b in pairs(self.purchase) do b.TextColor3=name==mode and C.accent or C.text end
end
function UI:togglePlanning() self.planning.Visible=not self.planning.Visible;self.help.Visible=false;if self.planning.Visible and self.gamepad then GuiService.SelectedObject=self.pathButton end end
function UI:toggleDebug() self.debug.Visible=not self.debug.Visible;return self.debug.Visible end
function UI:toggleRadial(force)
 self.radialOpen=if force==nil then not self.radialOpen else force;self.radial.Visible=self.radialOpen
 if self.radialOpen then self.oldSelection=GuiService.SelectedObject;self:_highlightRadial();if self.gamepad then GuiService.SelectedObject=self.radialButtons[self.radialIndex] end
 elseif GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(self.radial) then GuiService.SelectedObject=nil end
 return self.radialOpen
end
function UI:_highlightRadial() for i,b in ipairs(self.radialButtons) do b.BackgroundColor3=i==self.radialIndex and Color3.fromRGB(55,114,93) or flat.button end end
function UI:radialStep(dx,dy)
 if not self.radialOpen or math.abs(dx)+math.abs(dy)<.15 then return end
 dy=-dy -- Thumbstick up uses +Y, whereas GUI screen coordinates point down.
 local best=-math.huge
 for i=1,#order do local a=-math.pi/2+(i-1)*math.pi*2/#order;local dot=dx*math.cos(a)+dy*math.sin(a);if dot>best then best=dot;self.radialIndex=i end end
 self:_highlightRadial();if self.gamepad then GuiService.SelectedObject=self.radialButtons[self.radialIndex] end
end
function UI:radialCycle(delta)
 if not self.radialOpen then return end
 self.radialIndex=(self.radialIndex-1+delta)%#order+1;self:_highlightRadial()
 if self.gamepad then GuiService.SelectedObject=self.radialButtons[self.radialIndex] end
end
function UI:radialConfirm() if self.radialOpen then local kind=order[self.radialIndex];self:toggleRadial(false);self.cb.mode(kind) end end
function UI:setRepairing(on) self.repairing=on;if self.repairButton and self.state then self.repairButton.Text=self.state.phase=="Preparation" and "Repair now" or (on and "Stop repair" or "Hold repair") end end
function UI:renderSelection(s,selection)
 local t,w=nil,nil
 if selection then
  for _,v in ipairs(s.towers) do if v.x==selection.x and v.z==selection.z then t=v;break end end
  for _,v in ipairs(s.walls) do if v.x==selection.x and v.z==selection.z then w=v;break end end
 end
 local supply=nil
 if selection then for _,v in ipairs(s.supplies or {}) do if v.x==selection.x and v.z==selection.z then supply=v;break end end end
 if not t and not w and supply then
  clearGui(self.selected);self.selected.Visible=true;self.minimap.Visible=false;self.selectedKey=nil
  text(self.selected,supply.kind,UDim2.fromOffset(14,12),UDim2.fromOffset(240,30),19)
  text(self.selected,Supplies.Types[supply.kind].Description,UDim2.fromOffset(14,62),UDim2.fromOffset(240,140),13,C.muted)
  text(self.selected,"Cost $"..supply.paidCost..(supply.peer and ("\nLinked endpoint: "..((supply.peer-1)%self.config.GridSize+1)..", "..(math.floor((supply.peer-1)/self.config.GridSize)+1)) or supply.kind=="Teleporter" and "\nPlace another endpoint to link." or ""),UDim2.fromOffset(14,211),UDim2.fromOffset(240,75),12)
  local remove=button(self.selected,"REMOVE · $"..math.floor(supply.paidCost*self.config.SellFraction),UDim2.fromOffset(12,310),UDim2.fromOffset(248,35),function() self.cb.action("removeSupply",{x=supply.x,z=supply.z}) end);enabled(remove,s.buildMode==true)
  button(self.selected,"CLOSE",UDim2.fromOffset(12,360),UDim2.fromOffset(248,30),function() if self.cb.clearSelection then self.cb.clearSelection() end end);return
 end
 if not t and not w then self.selected.Visible=false;self.selectedKey=nil;self.minimap.Visible=true;return end
 self.selected.Visible=true;self.minimap.Visible=false
 local key=if t then "T"..t.id..":"..t.x..":"..t.z..":"..tostring(t.rotation or 0)..":"..t.level..":"..t.points..":"..tostring(t.wall)..":"..t.targeting..":"..s.phase..":"..table.concat(t.perkChoices or {},",") else "W"..w.id..":"..s.phase
 if self.selectedKey~=key then
  self.selectedKey=key;local restoreFocus=GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(self.selected);clearGui(self.selected)
  local f=self.selected
  button(f,"X",UDim2.fromOffset(235,8),UDim2.fromOffset(27,25),function() if self.cb.clearSelection then self.cb.clearSelection() end end)
  text(f,t and t.kind or w.kind=="Gate" and "Allied Gate" or "Bastion wall",UDim2.fromOffset(14,9),UDim2.fromOffset(245,27),19)
  self.status=text(f,"",UDim2.fromOffset(14,40),UDim2.fromOffset(245,17),10,C.accent)
  self.health=text(f,"",UDim2.fromOffset(14,64),UDim2.fromOffset(245,18),11)
  self.hpFill=meter(f,"Health",88,C.accent)
  self.xp=text(f,"",UDim2.fromOffset(14,97),UDim2.fromOffset(245,18),10,C.gold)
  self.xpFill=meter(f,"Experience",122,C.gold)
  if t then
   local scroll=Instance.new("ScrollingFrame");scroll.Name="StatUpgrades";scroll.Position=UDim2.fromOffset(10,139);scroll.Size=UDim2.fromOffset(252,205);scroll.BackgroundTransparency=1;scroll.BorderSizePixel=0;scroll.ScrollBarThickness=3;scroll.Parent=f
   self.statLabels={};local y=0
   local chosen={};for _,d in ipairs(Perks) do if t.perks and t.perks[d.id] then table.insert(chosen,d.name) end end
   if #chosen>0 then text(scroll,"Abilities: "..table.concat(chosen,", "),UDim2.fromOffset(4,0),UDim2.fromOffset(239,42),10,C.gold);y=46 end
   for _,stat in ipairs(self.cb.stats(t.kind)) do
    self.statLabels[stat]=text(scroll,stat,UDim2.fromOffset(4,y),UDim2.fromOffset(205,25),10,C.muted)
    if t.points>0 and (s.phase=="Preparation" or s.phase=="Combat") then button(scroll,"+",UDim2.fromOffset(217,y),UDim2.fromOffset(26,25),function() self.cb.action("upgrade",{x=t.x,z=t.z,stat=stat}) end,Color3.fromRGB(48,104,84)) end;y+=28
   end;scroll.CanvasSize=UDim2.fromOffset(0,y)
   self.targetButton=button(f,"Target: "..t.targeting,UDim2.fromOffset(12,354),UDim2.fromOffset(248,27),function() local modes={"First","Nearest","Strongest"};self.cb.action("target",{x=t.x,z=t.z,mode=modes[(table.find(modes,t.targeting) or 1)%3+1]}) end);enabled(self.targetButton,s.phase=="Preparation" or s.phase=="Combat")
   self.repairButton=button(f,"",UDim2.fromOffset(12,391),UDim2.fromOffset(118,30),function()
    if self.state.phase=="Preparation" then self.cb.action("repair",{x=t.x,z=t.z})
    elseif self.cb.repairHold then self:setRepairing(not self.repairing);self.cb.repairHold(t,self.repairing) end
   end)
   local sell=button(f,"Sell $"..math.floor((t.paidCost or self.defs[t.kind].Cost)*self.config.SellFraction),UDim2.fromOffset(140,391),UDim2.fromOffset(120,30),function() self.cb.action("sell",{x=t.x,z=t.z}) end,Color3.fromRGB(108,66,54));enabled(sell,s.phase=="Preparation" and s.buildMode==true)
   local relocate=button(f,"Relocate",UDim2.fromOffset(12,430),UDim2.fromOffset(118,30),function() if self.cb.relocate then self.cb.relocate(t) end end);enabled(relocate,s.phase=="Preparation" and s.buildMode==true)
   if w then local support=button(f,"Remove support",UDim2.fromOffset(140,430),UDim2.fromOffset(120,30),function() self.cb.action("sell",{x=w.x,z=w.z,wallOnly=true}) end);enabled(support,s.phase=="Preparation" and s.buildMode==true) else text(f,"Keep close for repair",UDim2.fromOffset(140,430),UDim2.fromOffset(120,30),9,C.muted) end
  else
   text(f,w.kind=="Gate" and "Allied troops pass through this gate. Enemies must route around it.\n\nGates cannot support a tower." or "Permanent to normal monsters.\n\nSupports one protected tower with half range.\n\nFree walls restore allowance when removed; paid walls refund normal sell value.",UDim2.fromOffset(14,145),UDim2.fromOffset(244,160),12,C.muted)
   local sell=button(f,w.free and "Remove · restore free wall" or "Sell wall",UDim2.fromOffset(12,340),UDim2.fromOffset(248,34),function() self.cb.action("sell",{x=w.x,z=w.z,wallOnly=true}) end,Color3.fromRGB(108,66,54));enabled(sell,s.phase=="Preparation" and s.buildMode==true)
  end
  if t then
   self.milestoneButton=button(f,"",UDim2.fromOffset(12,474),UDim2.fromOffset(248,28),function() self:openMilestone(t) end,flat.selected)
  end
  if self.gamepad and restoreFocus then GuiService.SelectedObject=self.selected:FindFirstChildWhichIsA("TextButton",true) end
 end
 self.status.Text=t and ("LEVEL "..t.level.." · "..(t.mutation and Mutations[t.mutation] and Mutations[t.mutation].name or "Normal")..(t.wall and " · MOUNTED" or "")) or "NORMAL ENEMIES CANNOT DAMAGE THIS WALL"
 local hp,maxhp=t and t.hp or w.hp,t and t.stats.Health or w.maxHP
 self.health.Text="Health "..math.ceil(hp).." / "..math.ceil(maxhp);self.hpFill.Size=UDim2.fromScale(math.clamp(hp/maxhp,0,1),1)
 self.xp.Text=t and ("XP "..math.floor(t.xp).." / "..t.nextXP.."   ·   "..t.points.." points") or ((w.free and "FREE WALL" or "PURCHASED WALL").." · "..w.x..", "..w.z)
 self.xpFill.Size=UDim2.fromScale(t and math.clamp(t.xp/t.nextXP,0,1) or 0,1)
 if t and self.milestoneButton then
  self.milestoneButton.Text=#(t.perkChoices or {})>0 and "CHOOSE MILESTONE UPGRADE" or ("Next milestone: level "..((math.floor(t.level/(s.milestoneInterval or 10))+1)*(s.milestoneInterval or 10)))
  enabled(self.milestoneButton,#(t.perkChoices or {})>0)
 end
 if t then for stat,label in pairs(self.statLabels or {}) do label.Text=stat.."   "..fmt(t.stats[stat] or 0) end;self:setRepairing(self.repairing) end
end
function UI:openMilestone(t)
 self.choiceTower=t;self.choicePanel.Visible=true
 for i,b in ipairs(self.choiceButtons) do
  local id=t.perkChoices and t.perkChoices[i];b.Visible=id~=nil
  for _,d in ipairs(Perks) do if d.id==id then b.Text=d.name.."\n\n"..d.description end end
 end
 if self.gamepad then GuiService.SelectedObject=self.choiceButtons[1] end
end
function UI:_updateMap(s)
 self.dotPool=self.dotPool or {};local used=0
 local n=self.config.GridSize
 local function dot(x,z,color,size)
  if type(x)~="number" or type(z)~="number" then return end
  used+=1;local d=self.dotPool[used]
  if not d then d=Instance.new("Frame");d.AnchorPoint=Vector2.new(.5,.5);d.BorderSizePixel=0;d.Parent=self.mapDots;self.dotPool[used]=d end
  d.Visible=true;d.Position=UDim2.fromScale((x-.5)/n,(z-.5)/(n+6));d.Size=UDim2.fromOffset(size,size);d.BackgroundColor3=color
 end
 for _,w in ipairs(s.walls) do dot(w.x,w.z,C.muted,3) end
 for _,t in ipairs(s.towers) do dot(t.x,t.z,C.gold,4) end
 for _,e in ipairs(s.enemyGroups or s.enemyPositions or s.enemyMarkers or {}) do dot(e.x,e.z,C.danger,4) end
 for _,ally in ipairs(s.allyMarkers or {}) do dot(ally.x,ally.z,Color3.fromRGB(121,191,250),3) end
 for _,entry in ipairs(s.entryChoices or {}) do dot(entry.x,entry.z,C.muted,5) end
 for _,portal in ipairs(s.portalSites or {}) do if portal.state~="Dormant" or self.planning.Visible then dot(portal.x,portal.z,portal.state=="Active" and C.danger or C.gold,6) end end
 for _,t in ipairs(s.terrain or {}) do if t.kind~="Bridge" then dot(t.x,t.z,Color3.fromRGB(69,113,143),3) end end
 if s.spawn then dot(s.spawn.x,s.spawn.z,Color3.fromRGB(242,143,91),7) end
 if s.goal then dot(s.goal.x,s.goal.z,C.accent,7) end
 local p=s.player and (s.player.position or s.player.pos)
 if not p then local char=self.player.Character;local root=char and char:FindFirstChild("HumanoidRootPart");if root then p={x=root.Position.X/self.config.CellSize+(n+1)/2,z=root.Position.Z/self.config.CellSize+(n+1)/2} end end
 if p then dot(p.x,p.z,Color3.new(1,1,1),6) end
 for _,at in pairs(self.config.Stations) do dot(at.x,at.z,C.accent,5) end
 for i=used+1,#self.dotPool do self.dotPool[i].Visible=false end
end
function UI:updateLoadout(s)
 local keys={};for i=1,6 do local card=s.loadout and s.loadout[i];keys[i]=(card and card.kind or "").."/"..(card and card.mutation or "") end
 local key=table.concat(keys,":")
 if key==self.portraitKey then return end;self.portraitKey=key
 for _,p in ipairs(self.portraits) do p:Destroy() end;self.portraits={}
 for _,badge in pairs(self.hotbarBadges) do badge:Destroy() end;self.hotbarBadges={}
 for i=1,6 do local card=s.loadout and s.loadout[i];local kind=card and card.kind or "";local b=self.purchase["Slot"..i]
  if self.defs[kind] then self.hotbarBadges[i]=Style.badge(b,card.mutation,UDim2.fromOffset(84,63)) end
  if self.defs[kind] then local p=Portrait.add(b,kind,UDim2.fromOffset(10,16),UDim2.fromOffset(94,69));p.Visible=self.qualityButton.Text~="ART: LOW";table.insert(self.portraits,p);b.BackgroundColor3=flat.button end
 end
end
function UI:update(s,selection)
 self.state=s;local p=s.player or s.playerState or {};local now=s.time or 0
 self:updateLoadout(s)
 if s.phase=="Combat" and self.progressWave~=s.wave then self.progressWave=s.wave;self.waveStartCount=s.remaining end
 self.hud.Text=string.format("$ %d     CORE %d/%d     WAVE %d/%d     ENEMIES %d",s.money,s.health,s.baseHealth or 100,s.wave,s.waveCount or 20,s.remaining)
 if s.siege then self.hud.Text=string.format("$ %d     CORE %d/%d     SIEGE %ds     ENEMIES %d",s.money,s.health,s.baseHealth or 100,math.ceil(s.siege.remaining),s.remaining) end
 self.phase.Text=not s.siege and s.phase=="Combat" and ("WAVE "..s.wave.." / "..(s.waveCount or 20).." · "..#(s.activeWaves or {}).." ACTIVE WAVES") or (string.upper(s.phase).." · "..#s.towers.." TOWERS / "..#s.walls.." WALLS")
 local total=s.waveEnemyTotal or s.waveTotal or self.waveStartCount or s.remaining;local progress=total>0 and 1-s.remaining/total or (s.phase=="Preparation" and 1 or 0);self.progress.Size=UDim2.fromScale(math.clamp(progress,0,1),1)
 local buffs={};for _,b in pairs(p.buffs or s.buffs or {}) do if type(b)=="table" then local left=math.max(0,(b.expiresAt or b.expires or b.endsAt or now)-now);if left>0 then table.insert(buffs,(b.source or b.id or b.kind or "Buff").." "..math.ceil(left).."s") end end end
 local shield=type(s.coreShield)=="table" and (s.coreShield.amount or s.coreShield.strength or 0) or (s.coreShield or 0)
 if shield>0 then table.insert(buffs,"Shield "..math.ceil(shield)) end
 self.buffText.Text=#buffs>0 and table.concat(buffs,"  ·  ") or (s.phase=="Combat" and "Visit utility stations for temporary advantages" or ("Entry "..s.spawn.x..", "..s.spawn.z.." · Plan shows four candidate entries before starting."))
 local ready=math.max(0,(p.rallyReadyAt or 0)-now);self.rallyButton.Text=ready>0 and ("RALLY\n"..math.ceil(ready).."s cooldown") or ("RALLY\n"..(self.gamepad and "D-pad Up" or "F").." · +20% speed");enabled(self.rallyButton,s.phase=="Combat" and ready<=0)
 local free=s.freeWallsRemaining or 0;self.freeLabel.Text=free.." / "..(s.freeWallsTotal or self.config.FreeWalls or 25).." free walls remaining"
 self.currency.Text="$"..s.money
 self.coreHP.Text=math.ceil(s.health).." / "..(s.baseHealth or 100);self.coreFill.Size=UDim2.fromScale(math.clamp(s.health/(s.baseHealth or 100),0,1),1)
 local elapsed=math.floor(s.time or 0);self.clock.Text=string.format("%02d:%02d",math.floor(elapsed/60),elapsed%60)
 self.hud.Text="Wave "..s.wave.." / "..(s.waveCount or 20).."    Enemies "..s.remaining
 enabled(self.buildButton,s.phase=="Preparation" or s.phase=="Combat")
 self.buildButton.Text=s.buildMode and "EXIT BUILD MODE · B" or "BUILD MODE · B";self.buildButton.BackgroundColor3=s.buildMode and flat.selected or flat.button
 self.supplyTray.Visible=(s.phase=="Preparation" or s.phase=="Combat") and s.buildMode==true and not self.planning.Visible and self.supplyOpen~=false and not self.selected.Visible
 for _,kind in ipairs(Supplies.Order) do local d=Supplies.Types[kind];local price=kind=="Wall" and free>0 and 0 or d.Cost;local b=self.supplyButtons[kind];b.Text=kind.." · "..(price==0 and "FREE" or "$"..price);b.BackgroundColor3=self.mode==kind and flat.selected or flat.button;enabled(b,s.buildMode==true and s.money>=price) end
 local roles={Brawler="MELEE",Sniper="LONG RANGE",Summoner="SUMMON",Banker="ECONOMY",Engineer="REPAIR",Pyromancer="FIRE",Cryomancer="FROST",Tesla="CHAIN",Artillery="BLAST",King="COMMAND"}
 for i=1,6 do
  local key="Slot"..i;local card=s.loadout and s.loadout[i];local cost=card and card.cost or math.huge;local mutation=card and Mutations[card.mutation]
  local name=card and card.kind~="" and card.kind or "Empty"
  local b=self.purchase[key];b.Text=name.."\n"..(mutation and mutation.name or "Normal").." · "..(cost==math.huge and "--" or "$"..cost)
  b.BackgroundColor3=self.mode==key and flat.selected or flat.surface;local border=b:FindFirstChild("CardBorder");if border then border.Color=self.mode==key and flat.accent or flat.line;border.Thickness=self.mode==key and 3 or 2 end;enabled(b,cost~=math.huge);b.TextTransparency=s.money<cost and .45 or 0
  local level=1;for _,t in ipairs(s.towers) do if card and t.unitID==card.id then level=math.max(level,t.level) end end
  self.cardLevels[i].Text=(level>1 and "Best " or "Lv.")..level;self.cardRoles[i].Text=roles[name] or "EMPTY SLOT"
  self.radialButtons[i].Text=name..(mutation and ("\n"..mutation.name) or "");enabled(self.radialButtons[i],cost~=math.huge)
 end
 self.radialButtons[7].Text="BUILDING\nSUPPLIES"
 self.portalIntervalButton.Text="PORTAL EVERY "..(s.portalInterval or 5).." WAVES";enabled(self.portalIntervalButton,s.phase=="Preparation")
 local warning=nil;local active=1
 for _,p in ipairs(s.portalSites or {}) do if p.state=="Warning" then warning=p elseif p.state=="Active" then active+=1 end end
 self.portalNotice.Visible=warning~=nil and s.phase=="Combat"
 if warning then self.portalNotice.Text="NEW PORTAL OPENS IN "..math.ceil(math.max(0,warning.opensAt-(s.realTime or 0))).."s · GUARD THE CORE" end
 self.autoSkipButton.Text=s.autoSkip and (s.nextWaveIn and ("AUTO SKIP: "..math.ceil(s.nextWaveIn).."s") or "AUTO SKIP: ON") or "AUTO SKIP: OFF"
 self.speedButton.Text="SPEED: "..(s.speed or 1).."×"
 if s.siege then
  self.start.Text=s.phase=="Preparation" and ("START SIEGE EARLY\n"..math.ceil(s.siege.buildRemaining).."s prep left") or ("HOLD THE CORE\n"..math.ceil(s.siege.remaining).."s left")
  enabled(self.start,s.phase=="Preparation")
 else
  if s.phase=="Preparation" then self.start.Text="START RUN"
  elseif s.phase=="Combat" then
   self.start.Text=s.canSendNext and ("SEND WAVE "..(s.wave+1).."\n"..s.remaining.." enemies remain") or ((s.wave>=(s.waveCount or 20) and "FINAL WAVE" or "WAVE SPAWNING").."\n"..s.remaining.." remaining")
  else self.start.Text="MATCH COMPLETE" end
  enabled(self.start,s.canSendNext==true)
 end
 self.autoSkipButton.Visible=not s.siege;enabled(self.autoSkipButton,not s.siege);enabled(self.speedButton,not s.siege)
 local upcoming={};for _,g in ipairs(s.upcoming or {}) do table.insert(upcoming,g[2].." "..g[1]) end
 self.phaseHint.Text=(s.locked and "Layout locked after first wave." or ((s.terrainKind or "Field").." · Entry "..s.spawn.x..", "..s.spawn.z)).."\nNext: "..table.concat(upcoming,", ")
 if s.siege then self.phaseHint.Text="RED chooses enemy sends. BLUE holds the core.\nSiege speed is fixed at 1x for both players." end
 local canLayout=s.phase=="Preparation" and not s.locked and s.buildMode==true
 for i,b in ipairs(self.entryButtons) do local choice=s.entryChoices and s.entryChoices[i];b.Visible=canLayout and choice~=nil;if choice then b.Text="ENTRY "..i.." · "..choice.x..", "..choice.z;b.BackgroundColor3=choice.x==s.spawn.x and choice.z==s.spawn.z and flat.selected or flat.button end end
 self.portalIntervalButton.Visible=canLayout and not s.siege;self.randomEntry.Visible=canLayout;enabled(self.randomEntry,canLayout and #(s.entryChoices or {})>0)
 self.spawnButton.Visible=canLayout;self.goalButton.Visible=canLayout;self.boundaryTitle.Visible=canLayout
 for side,b in pairs(self.boundaries) do b.Visible=canLayout;b.BackgroundColor3=side==s.boundary and Color3.fromRGB(48,104,84) or flat.button end
 if not self.noticeUntil or os.clock()>self.noticeUntil then self.message.Text=s.message or "";self.message.TextColor3=C.text end
 local d={};for i,v in ipairs(s.decisions or {}) do if i>4 then break end;table.insert(d,v.kind.." #"..v.id.." → "..v.mode..(v.target and " ATTACK #"..v.target or "")) end
 self.debugText.Text=string.format("NAVIGATION INSPECTOR\n\nEnemies %d   Towers %d   Summons %d\nShared field rebuilds %d   Last %.2fms\nSimulation step %.2fms\nRoute %s  ·  Peace %.1fs / Combat %.1fs\n\n%s",s.enemyCount,#s.towers,s.summonCount,s.navRebuilds,s.navMS,s.tickMS,s.routeMode,s.peaceTime,s.combatTime,table.concat(d,"\n"))
 self:renderSelection(s,selection);self:_updateMap(s)
 self.over.Visible=s.phase=="Victory" or s.phase=="Defeat"
 self.restartButton.Text="RETURN TO LOBBY"
 if self.over.Visible then self.choicePanel.Visible=false;self.overTitle.Text=s.phase=="Victory" and "THE BASTION STANDS" or "THE CORE HAS FALLEN";self.overText.Text=(s.message or "").."\n\n"..s.kills.." enemies defeated · "..s.leaks.." reached your core" end
end
UI.colors=C
return UI
