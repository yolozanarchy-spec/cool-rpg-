local UI={};UI.__index=UI
local C={bg=Color3.fromRGB(19,29,36),panel=Color3.fromRGB(27,40,48),line=Color3.fromRGB(66,84,91),text=Color3.fromRGB(235,239,229),muted=Color3.fromRGB(157,177,178),accent=Color3.fromRGB(100,219,190),gold=Color3.fromRGB(238,193,113),danger=Color3.fromRGB(238,134,113)}
local function corner(obj,n) local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,n or 8);c.Parent=obj end
local function frame(parent,name,pos,size,color)
 local f=Instance.new("Frame");f.Name=name;f.Position=pos;f.Size=size;f.BackgroundColor3=color or C.panel;f.BackgroundTransparency=.06;f.BorderSizePixel=0;f.Parent=parent;corner(f)
 local s=Instance.new("UIStroke");s.Color=C.line;s.Transparency=.4;s.Parent=f;return f
end
local function text(parent,value,pos,size,fontSize,color)
 local t=Instance.new("TextLabel");t.BackgroundTransparency=1;t.Position=pos;t.Size=size;t.Text=value;t.TextColor3=color or C.text;t.Font=Enum.Font.GothamMedium;t.TextSize=fontSize or 14;t.TextXAlignment=Enum.TextXAlignment.Left;t.TextYAlignment=Enum.TextYAlignment.Center;t.TextWrapped=true;t.Parent=parent;return t
end
local function button(parent,value,pos,size,callback,color)
 local b=Instance.new("TextButton");b.Position=pos;b.Size=size;b.Text=value;b.TextColor3=C.text;b.BackgroundColor3=color or Color3.fromRGB(44,65,71);b.BorderSizePixel=0;b.Font=Enum.Font.GothamBold;b.TextSize=12;b.AutoButtonColor=true;b.Parent=parent;corner(b,6);b.Activated:Connect(callback);return b
end
function UI.new(player,defs,config,callbacks)
 local self=setmetatable({defs=defs,config=config,cb=callbacks,selection=nil,mode=nil},UI)
 local gui=Instance.new("ScreenGui");gui.Name="PathforgeHUD";gui.ResetOnSpawn=false;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;gui.Parent=player:WaitForChild("PlayerGui");self.gui=gui
 local scale=Instance.new("UIScale");scale.Scale=1;scale.Parent=gui;self.scale=scale
 local top=frame(gui,"Header",UDim2.fromOffset(18,14),UDim2.new(1,-36,0,76),C.bg)
 text(top,"P A T H F O R G E",UDim2.fromOffset(20,8),UDim2.fromOffset(260,30),23,C.text)
 text(top,"BUILD THE PATH. HOLD THE LINE.",UDim2.fromOffset(21,40),UDim2.fromOffset(280,22),10,C.muted)
 self.hud=text(top,"",UDim2.new(.38,0,0,12),UDim2.new(.62,-20,0,28),17,C.gold)
 self.phase=text(top,"",UDim2.new(.38,0,0,42),UDim2.new(.62,-20,0,20),11,C.muted)
 local left=frame(gui,"Planning",UDim2.fromOffset(18,104),UDim2.fromOffset(238,334))
 text(left,"THE BASTION",UDim2.fromOffset(16,10),UDim2.fromOffset(210,26),15)
 self.phaseHint=text(left,"",UDim2.fromOffset(16,40),UDim2.fromOffset(206,55),11,C.muted)
 self.spawnButton=button(left,"Choose enemy entry",UDim2.fromOffset(14,106),UDim2.fromOffset(210,30),function() callbacks.mode("Spawn") end)
 self.goalButton=button(left,"Place bastion core",UDim2.fromOffset(14,144),UDim2.fromOffset(210,30),function() callbacks.mode("Goal") end)
 text(left,"BLOCK ONE BOUNDARY",UDim2.fromOffset(16,185),UDim2.fromOffset(210,18),10,C.muted)
 self.boundaries={};for i,side in ipairs({"North","East","South","West"}) do self.boundaries[side]=button(left,side,UDim2.fromOffset(14+(i-1)*54,210),UDim2.fromOffset(48,30),function() callbacks.action("boundary",{side=side}) end) end
 self.pathButton=button(left,"Route preview: ON",UDim2.fromOffset(14,253),UDim2.fromOffset(210,30),function() callbacks.path() end)
 self.debugButton=button(left,"Navigation inspector",UDim2.fromOffset(14,291),UDim2.fromOffset(210,28),function() self.debug.Visible=not self.debug.Visible end)
 local help=frame(gui,"Controls",UDim2.fromOffset(18,452),UDim2.fromOffset(238,129))
 text(help,"FIELD CONTROLS",UDim2.fromOffset(16,9),UDim2.fromOffset(206,22),11,C.accent)
 text(help,"WASD / middle drag  ·  Pan\nScroll  ·  Zoom      R  ·  Rotate\n1–5  ·  Towers      6  ·  Wall\nRight click / Esc  ·  Cancel\nDrag left mouse to lay walls",UDim2.fromOffset(16,34),UDim2.fromOffset(206,84),11,C.muted)
 self.selected=frame(gui,"Selected",UDim2.new(1,-302,0,104),UDim2.fromOffset(284,510));self.selected.Visible=false
 self.debug=frame(gui,"Debug",UDim2.fromOffset(270,104),UDim2.fromOffset(350,235));self.debug.Visible=false
 self.debugText=text(self.debug,"",UDim2.fromOffset(16,12),UDim2.new(1,-32,1,-24),11,C.accent);self.debugText.TextYAlignment=Enum.TextYAlignment.Top
 local bottom=frame(gui,"BuildMenu",UDim2.new(.5,-510,1,-136),UDim2.fromOffset(1020,118),C.bg);self.bottom=bottom
 text(bottom,"YOUR DEFENSE",UDim2.fromOffset(16,8),UDim2.fromOffset(200,18),10,C.muted)
 self.purchase={};for i,kind in ipairs({"Brawler","Sniper","Summoner","Banker","Engineer"}) do
  local d=defs[kind];self.purchase[kind]=button(bottom,i.."  "..kind.."\n$"..d.Cost,UDim2.fromOffset(14+(i-1)*126,32),UDim2.fromOffset(118,67),function() callbacks.mode(kind) end,Color3.new(table.unpack(d.Color)):Lerp(C.bg,.65))
 end
 self.purchase.Wall=button(bottom,"6  WALL\n$"..config.WallCost.." · drag to build",UDim2.fromOffset(644,32),UDim2.fromOffset(138,67),function() callbacks.mode("Wall") end)
 self.start=button(bottom,"START WAVE  →",UDim2.fromOffset(798,32),UDim2.fromOffset(208,67),function() callbacks.action("start",{}) end,Color3.fromRGB(49,121,105))
 self.message=text(gui,"",UDim2.new(.5,-330,1,-183),UDim2.fromOffset(660,35),13,C.text);self.message.TextXAlignment=Enum.TextXAlignment.Center;self.message.BackgroundColor3=C.bg;self.message.BackgroundTransparency=.1;corner(self.message)
 self.tool=text(gui,"SELECT · Click a tower to inspect",UDim2.new(.5,-250,0,99),UDim2.fromOffset(500,27),11,C.accent);self.tool.TextXAlignment=Enum.TextXAlignment.Center
 local over=frame(gui,"GameOver",UDim2.new(.5,-230,.5,-140),UDim2.fromOffset(460,280),C.bg);over.Visible=false;self.over=over
 self.overTitle=text(over,"",UDim2.fromOffset(25,30),UDim2.fromOffset(410,50),28,C.accent);self.overTitle.TextXAlignment=Enum.TextXAlignment.Center
 self.overText=text(over,"",UDim2.fromOffset(30,90),UDim2.fromOffset(400,90),14,C.muted);self.overText.TextXAlignment=Enum.TextXAlignment.Center
 button(over,"REBUILD THE BASTION",UDim2.fromOffset(50,205),UDim2.fromOffset(360,45),function() callbacks.action("restart",{}) end,Color3.fromRGB(49,121,105))
 return self
end
function UI:notify(message,ok)
 self.noticeUntil=os.clock()+3;self.message.Text=message;self.message.TextColor3=if ok then C.accent else C.danger
end
function UI:setMode(mode,rotation)
 self.mode=mode;self.tool.Text=if mode then string.upper(mode).." · Click to place   |   Rotation "..rotation.."°   |   Right click cancels" else "SELECT · Click a tower or wall to inspect"
 for name,b in pairs(self.purchase) do b.TextColor3=if mode==name then C.accent else C.text end
end
local function fmt(v) return if math.abs(v)>=100 then string.format("%.0f",v) else string.format("%.1f",v) end
function UI:renderSelection(state,selection)
 if not selection then self.selected.Visible=false;self.selectedKey=nil;return end
 local t=nil;local w=nil;for _,v in ipairs(state.towers) do if v.x==selection.x and v.z==selection.z then t=v end end
 for _,v in ipairs(state.walls) do if v.x==selection.x and v.z==selection.z then w=v end end
 if not t and not w then self.selected.Visible=false;self.selectedKey=nil;return end
 self.selected.Visible=true
 local signature=if t then "T"..t.id..":"..t.level..":"..t.points..":"..t.targeting..":"..tostring(t.wall)..":"..state.phase else "W"..w.id..":"..state.phase
 if self.selectedKey~=signature then
  self.selectedKey=signature
  for _,child in ipairs(self.selected:GetChildren()) do if child:IsA("GuiObject") then child:Destroy() end end
  local f=self.selected
  text(f,t and t.kind or "Bastion wall",UDim2.fromOffset(18,13),UDim2.fromOffset(250,28),21)
  self.status=text(f,"",UDim2.fromOffset(18,47),UDim2.fromOffset(250,20),11,C.accent)
  self.health=text(f,"",UDim2.fromOffset(18,75),UDim2.fromOffset(250,20),12)
  self.xp=text(f,"",UDim2.fromOffset(18,101),UDim2.fromOffset(250,20),11,C.gold)
  if t then
   local scroll=Instance.new("ScrollingFrame");scroll.Name="StatUpgrades";scroll.Position=UDim2.fromOffset(14,135);scroll.Size=UDim2.fromOffset(256,235);scroll.BackgroundTransparency=1;scroll.BorderSizePixel=0;scroll.ScrollBarThickness=3;scroll.Parent=f
   local hpBar=frame(f,"HealthTrack",UDim2.fromOffset(18,96),UDim2.fromOffset(248,3),C.line);hpBar.BackgroundTransparency=0;self.hpFill=Instance.new("Frame");self.hpFill.BorderSizePixel=0;self.hpFill.BackgroundColor3=C.accent;self.hpFill.Size=UDim2.fromScale(1,1);self.hpFill.Parent=hpBar
   local xpBar=frame(f,"XPTrack",UDim2.fromOffset(18,128),UDim2.fromOffset(248,3),C.line);xpBar.BackgroundTransparency=0;self.xpFill=Instance.new("Frame");self.xpFill.BorderSizePixel=0;self.xpFill.BackgroundColor3=C.gold;self.xpFill.Size=UDim2.fromScale(0,1);self.xpFill.Parent=xpBar
   local y=0
   for _,stat in ipairs(self.cb.stats(t.kind)) do
    local row=text(scroll,stat.."   "..fmt(t.stats[stat]),UDim2.fromOffset(4,y),UDim2.fromOffset(204,28),11,C.muted)
    if t.points>0 and state.phase=="Preparation" then button(scroll,"+",UDim2.fromOffset(216,y),UDim2.fromOffset(30,26),function() self.cb.action("upgrade",{x=t.x,z=t.z,stat=stat}) end,Color3.fromRGB(51,111,96)) end
    y+=32
   end;scroll.CanvasSize=UDim2.fromOffset(0,y)
   button(f,"Target: "..t.targeting,UDim2.fromOffset(16,383),UDim2.fromOffset(252,30),function()
    local options={"First","Nearest","Strongest"};local index=table.find(options,t.targeting) or 1;self.cb.action("target",{x=t.x,z=t.z,mode=options[index%#options+1]})
   end)
   button(f,"Repair",UDim2.fromOffset(16,423),UDim2.fromOffset(120,32),function() self.cb.action("repair",{x=t.x,z=t.z}) end)
   button(f,"Sell  $"..math.floor(self.defs[t.kind].Cost*self.config.SellFraction),UDim2.fromOffset(146,423),UDim2.fromOffset(122,32),function() self.cb.action("sell",{x=t.x,z=t.z}) end,Color3.fromRGB(116,70,59))
   if w then button(f,"Sell support wall · tower drops",UDim2.fromOffset(16,465),UDim2.fromOffset(252,30),function() self.cb.action("sell",{x=w.x,z=w.z,wallOnly=true}) end) end
  else
   text(f,"Permanent to normal enemies.\nSupports one protected tower.\nMounted range is halved.\n\nFuture siege damage may destroy walls.",UDim2.fromOffset(18,140),UDim2.fromOffset(248,140),13,C.muted)
   button(f,"Sell wall  $"..math.floor(self.config.WallCost*self.config.SellFraction),UDim2.fromOffset(16,320),UDim2.fromOffset(252,35),function() self.cb.action("sell",{x=w.x,z=w.z,wallOnly=true}) end,Color3.fromRGB(116,70,59))
  end
 end
 self.status.Text=if t then "LEVEL "..t.level.."  ·  "..(t.wall and "PROTECTED / HALF RANGE" or "GROUND / VULNERABLE") else "WALL  ·  INDESTRUCTIBLE TO NORMAL ENEMIES"
 if t and self.hpFill then self.hpFill.Size=UDim2.fromScale(math.clamp(t.hp/t.stats.Health,0,1),1);self.xpFill.Size=UDim2.fromScale(math.clamp(t.xp/t.nextXP,0,1),1) end
 self.health.Text=if t then "Health  "..math.ceil(t.hp).." / "..math.ceil(t.stats.Health) else "Wall health  "..w.hp.." / "..w.maxHP
 self.xp.Text=if t then "XP "..math.floor(t.xp).." / "..t.nextXP.."   ·   "..t.points.." upgrade points" else "Cell "..w.x..", "..w.z
end
function UI:update(s,selection)
 self.hud.Text=string.format("$ %s     CORE %d / %d     WAVE %d / %d     ENEMIES %d",s.money,s.health,s.baseHealth,s.wave,s.waveCount,s.remaining)
 self.phase.Text=string.upper(s.phase).."   /   "..#s.towers.." TOWERS   /   "..#s.walls.." WALLS   /   "..s.kills.." ELIMINATED"
 local upcoming={};for _,group in ipairs(s.upcoming or {}) do table.insert(upcoming,group[2].." "..group[1]) end
 self.phaseHint.Text=if s.locked then "Layout locked. Rebuild defenses between waves.\nNext: "..table.concat(upcoming,", ") else "Choose an orange edge pad and a core cell. Block one boundary.\nDefault layout is ready to play."
 for side,b in pairs(self.boundaries) do b.BackgroundColor3=if side==s.boundary then Color3.fromRGB(52,113,98) else Color3.fromRGB(44,65,71);b.TextTransparency=s.locked and .6 or 0 end
 self.spawnButton.TextTransparency=s.locked and .6 or 0;self.goalButton.TextTransparency=s.locked and .6 or 0
 self.start.Text=if s.phase=="Combat" then "WAVE IN PROGRESS\n"..s.remaining.." enemies remaining" else "START WAVE "..math.min(s.wave+1,s.waveCount).."  →"
 self.start.BackgroundColor3=if s.phase=="Preparation" then Color3.fromRGB(49,121,105) else Color3.fromRGB(48,62,68)
 if not self.noticeUntil or os.clock()>self.noticeUntil then self.message.Text=s.message;self.message.TextColor3=C.text end
 local decisions={};for i,d in ipairs(s.decisions) do if i>5 then break end;table.insert(decisions,d.kind.." #"..d.id.." → "..d.mode..(d.target and " ATTACK #"..d.target or "")) end
 self.debugText.Text=string.format("NAVIGATION INSPECTOR\n\nEnemies %d   Towers %d   Summons %d\nFlow rebuilds %d   Last field %.2f ms\nLast simulation step %.2f ms\nPreview: %s   peaceful %.1fs / combat %.1fs\n\n%s",s.enemyCount,#s.towers,s.summonCount,s.navRebuilds,s.navMS,s.tickMS,s.routeMode,s.peaceTime,s.combatTime,table.concat(decisions,"\n"))
 self:renderSelection(s,selection)
 self.over.Visible=s.phase=="Victory" or s.phase=="Defeat"
 if self.over.Visible then self.overTitle.Text=s.phase=="Victory" and "THE BASTION STANDS" or "THE CORE HAS FALLEN";self.overText.Text=s.message.."\n\n"..s.kills.." enemies defeated · "..s.leaks.." reached your core" end
end
UI.colors=C
return UI
