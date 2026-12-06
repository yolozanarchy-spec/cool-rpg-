-- Collection/queue presentation; costs, rolls, roles and settings remain server owned.
local Players=game:GetService("Players");local Gui=game:GetService("GuiService")
local Shared=game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Catalog=require(Shared:WaitForChild("CollectionDefinitions"));local Mutations=require(Shared:WaitForChild("MutationDefinitions"))
local Portrait=require(script.Parent.PortraitController)
local L={};L.__index=L
local bg=Color3.fromRGB(20,29,37);local gold=Color3.fromRGB(242,202,126);local ink=Color3.fromRGB(232,238,229)
local function panel(parent,name,pos,size)
 local p=Instance.new("Frame");p.Name=name;p.Position=pos;p.Size=size;p.BackgroundColor3=bg;p.BorderSizePixel=0;p.Active=true;p.Parent=parent
 local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,10);c.Parent=p
 local s=Instance.new("UIStroke");s.Color=Color3.fromRGB(136,119,80);s.Transparency=.25;s.Parent=p;return p
end
local function label(parent,value,pos,size,font,color)
 local t=Instance.new("TextLabel");t.BackgroundTransparency=1;t.Position=pos;t.Size=size;t.Text=value;t.TextWrapped=true;t.Font=Enum.Font.GothamMedium;t.TextSize=font or 13;t.TextColor3=color or ink;t.TextXAlignment=Enum.TextXAlignment.Left;t.Parent=parent;return t
end
local function button(parent,value,pos,size,fn,color)
 local b=Instance.new("TextButton");b.Position=pos;b.Size=size;b.Text=value;b.BackgroundColor3=color or Color3.fromRGB(47,70,72);b.TextColor3=ink;b.TextWrapped=true;b.Font=Enum.Font.GothamBold;b.TextSize=12;b.BorderSizePixel=0;b.Selectable=true;b.Parent=parent
 local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,6);c.Parent=b;b.Activated:Connect(fn);return b
end
local function enabled(b,on) b.Active=on;b.Selectable=on;b.AutoButtonColor=on;b.TextTransparency=on and 0 or .5 end
local function name(id) local p=id and Players:GetPlayerByUserId(id);return p and p.DisplayName or (id and tostring(id) or "Open seat") end
local function unit(profile,id) for _,u in ipairs(profile.units) do if u.id==id then return u end end;return nil end
function L.new(c)
 local self=setmetatable({c=c,slot=1,recruit=1,page=1,budget="Standard",buildTime=60,duration=180},L)
 local g=Instance.new("ScreenGui");g.Name="PathforgeLobbyHUD";g.ResetOnSpawn=false;g.DisplayOrder=20;g.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;g.Parent=c.player:WaitForChild("PlayerGui");self.gui=g
 local scale=Instance.new("UIScale");scale.Parent=g;self.scale=scale
 self.header=panel(g,"LobbyHeader",UDim2.fromOffset(16,12),UDim2.new(1,-32,0,86))
 label(self.header,"P A T H F O R G E",UDim2.fromOffset(18,9),UDim2.fromOffset(320,27),22,gold)
 self.balance=label(self.header,"Loading collection…",UDim2.fromOffset(18,44),UDim2.new(1,-220,0,22),13)
 self.save=label(self.header,"",UDim2.fromOffset(355,12),UDim2.new(1,-555,0,28),11,gold)
 self.workshopButton=button(self.header,"PLATFORM 3\nCollection workshop",UDim2.new(1,-184,0,13),UDim2.fromOffset(168,57),function() c.action("inventoryOpen",{}) end)
 self.returnButton=button(g,"FORFEIT & LOBBY",UDim2.new(1,-184,0,77),UDim2.fromOffset(168,30),function() c.action("lobbyReturn",{}) end,Color3.fromRGB(111,57,57));self.returnButton.Visible=false
 self.hint=panel(g,"LobbyGuide",UDim2.new(.5,-350,1,-117),UDim2.fromOffset(700,88))
 self.hintText=label(self.hint,"01  SOLO WAVES      02  RED / BLUE SIEGE      03  COLLECTION\nWalk onto a platform. Siege is one attacker against one defender.",UDim2.fromOffset(15,9),UDim2.new(1,-30,1,-18),14,gold)
 self.toast=label(g,"",UDim2.new(.5,-370,0,108),UDim2.fromOffset(740,50),14,gold);self.toast.TextXAlignment=Enum.TextXAlignment.Center
 self.queue=panel(g,"SiegeQueue",UDim2.new(1,-328,.5,-150),UDim2.fromOffset(312,300))
 self.queueText=label(self.queue,"",UDim2.fromOffset(16,12),UDim2.fromOffset(280,205),13)
 self.readyButton=button(self.queue,"READY",UDim2.fromOffset(14,228),UDim2.fromOffset(136,44),function() c.action("ready",{}) end)
 button(self.queue,"LEAVE QUEUE",UDim2.fromOffset(160,228),UDim2.fromOffset(138,44),function() c.action("leaveQueue",{}) end,Color3.fromRGB(104,60,58))
 self.settings=panel(g,"HostSettings",UDim2.new(.5,-285,.5,-200),UDim2.fromOffset(570,400))
 label(self.settings,"HOST THE SIEGE",UDim2.fromOffset(24,16),UDim2.fromOffset(522,35),23,gold)
 label(self.settings,"Both sides see these rules. Joining stays locked until you confirm. One player per side.",UDim2.fromOffset(24,60),UDim2.fromOffset(522,55),13)
 self.budgetButton=button(self.settings,"",UDim2.fromOffset(24,132),UDim2.fromOffset(522,45),function() self.budget=self.budget=="Standard" and "Generous" or "Standard";self:updateSettings() end)
 self.buildButton=button(self.settings,"",UDim2.fromOffset(24,190),UDim2.fromOffset(522,45),function() self.buildTime=self.buildTime==30 and 60 or self.buildTime==60 and 90 or 30;self:updateSettings() end)
 self.durationButton=button(self.settings,"",UDim2.fromOffset(24,248),UDim2.fromOffset(522,45),function() self.duration=self.duration==120 and 180 or self.duration==180 and 240 or 120;self:updateSettings() end)
 button(self.settings,"CONFIRM SETTINGS / OPEN JOINING",UDim2.fromOffset(24,324),UDim2.fromOffset(522,48),function() c.action("settings",{budget=self.budget,buildTime=self.buildTime,duration=self.duration}) end,Color3.fromRGB(55,111,91))
 self:updateSettings()
 self.inventory=panel(g,"CollectionWorkshop",UDim2.new(.5,-465,.5,-330),UDim2.fromOffset(930,660));self.inventory.Visible=false
 label(self.inventory,"COLLECTION WORKSHOP",UDim2.fromOffset(20,12),UDim2.fromOffset(485,30),22,gold)
 button(self.inventory,"15 TOWERS",UDim2.fromOffset(595,12),UDim2.fromOffset(155,32),function() self.roadmap.Visible=true;Gui.SelectedObject=self.roadmapClose end)
 self.closeButton=button(self.inventory,"CLOSE / B",UDim2.fromOffset(768,12),UDim2.fromOffset(143,32),function() c.action("inventoryClose",{}) end)
 self.slots={}
 for i=1,6 do self.slots[i]=button(self.inventory,"",UDim2.fromOffset(18+(i-1)*150,59),UDim2.fromOffset(144,65),function() self.slot=i;self:refreshCollection(true) end) end
 label(self.inventory,"Select an owned unit; equip it into the highlighted slot. Duplicate kinds use separate unit IDs.",UDim2.fromOffset(20,131),UDim2.fromOffset(890,29),11,gold)
 local scroll=Instance.new("ScrollingFrame");scroll.Name="OwnedUnits";scroll.Position=UDim2.fromOffset(18,171);scroll.Size=UDim2.fromOffset(365,350);scroll.BackgroundTransparency=1;scroll.BorderSizePixel=0;scroll.ScrollBarThickness=5;scroll.Parent=self.inventory;self.unitList=scroll
 button(self.inventory,"PREV",UDim2.fromOffset(18,533),UDim2.fromOffset(65,34),function() self.page=math.max(1,self.page-1);self:refreshCollection(true) end)
 self.pageText=label(self.inventory,"",UDim2.fromOffset(94,533),UDim2.fromOffset(210,34),12,gold)
 button(self.inventory,"NEXT",UDim2.fromOffset(314,533),UDim2.fromOffset(65,34),function() local p=self.app and self.app.collection;if p then self.page=math.min(math.ceil(#p.units/12),self.page+1);self:refreshCollection(true) end end)
 self.unitTitle=label(self.inventory,"Select a unit",UDim2.fromOffset(402,170),UDim2.fromOffset(504,38),20,gold)
 self.unitInfo=label(self.inventory,"",UDim2.fromOffset(402,212),UDim2.fromOffset(504,47),12)
 self.mutationButtons={};local keys={};for id in pairs(Mutations) do table.insert(keys,id) end;table.sort(keys)
 for i,id in ipairs(keys) do local d=Mutations[id];self.mutationButtons[id]=button(self.inventory,d.name.." · 1 chart\n"..d.description,UDim2.fromOffset(402+(i-1)%2*255,274+math.floor((i-1)/2)*58),UDim2.fromOffset(247,50),function() if self.selected then c.action("mutate",{unitID=self.selected,mutation=id}) end end) end
 self.equipButton=button(self.inventory,"EQUIP",UDim2.fromOffset(402,522),UDim2.fromOffset(502,45),function() if self.selected then c.action("equip",{unitID=self.selected,slot=self.slot}) end end,Color3.fromRGB(58,110,91))
 self.recruitButton=button(self.inventory,"",UDim2.fromOffset(18,599),UDim2.fromOffset(213,43),function() self.recruit=self.recruit%#Catalog.Active+1;self:refreshCollection(true) end)
 self.buyRecruit=button(self.inventory,"RECRUIT SELECTED · 100",UDim2.fromOffset(239,599),UDim2.fromOffset(219,43),function() c.action("recruit",{kind=Catalog.Active[self.recruit]}) end)
 self.buyCrate=button(self.inventory,"OPEN CRATE · 100",UDim2.fromOffset(466,599),UDim2.fromOffset(219,43),function() c.action("crate",{}) end,Color3.fromRGB(112,85,47))
 self.buyChart=button(self.inventory,"BUY TALENT CHART · 75",UDim2.fromOffset(693,599),UDim2.fromOffset(219,43),function() c.action("chart",{}) end)
 label(self.inventory,"Forge Coins only · 9 active crate outcomes, each 1/9 · duplicates are usable · no power rarities",UDim2.fromOffset(20,573),UDim2.fromOffset(890,24),10,gold)
 self.roadmap=panel(g,"TowerCatalogue",UDim2.new(.5,-315,.5,-300),UDim2.fromOffset(630,600));self.roadmap.Visible=false
 label(self.roadmap,"THE FIFTEEN TOWERS",UDim2.fromOffset(20,14),UDim2.fromOffset(590,35),22,gold)
 local list=Instance.new("ScrollingFrame");list.Position=UDim2.fromOffset(18,66);list.Size=UDim2.fromOffset(594,455);list.CanvasSize=UDim2.fromOffset(0,#Catalog.Catalogue*76);list.ScrollBarThickness=5;list.BackgroundTransparency=1;list.BorderSizePixel=0;list.Parent=self.roadmap
 for i,d in ipairs(Catalog.Catalogue) do label(list,d.id.." · "..d.role..(table.find(Catalog.Active,d.id) and " · PLAYABLE" or " · PLANNED BATCH "..d.batch).."\n"..d.mechanic,UDim2.fromOffset(4,(i-1)*76),UDim2.fromOffset(570,68),13,table.find(Catalog.Active,d.id) and ink or gold) end
 self.roadmapClose=button(self.roadmap,"BACK TO COLLECTION",UDim2.fromOffset(20,542),UDim2.fromOffset(590,38),function() self.roadmap.Visible=false;Gui.SelectedObject=self.closeButton end)
 self.attack=panel(g,"AttackCommander",UDim2.fromOffset(18,130),UDim2.fromOffset(294,410))
 self.attackText=label(self.attack,"",UDim2.fromOffset(16,13),UDim2.fromOffset(262,85),15,gold)
 self.sendButtons={};for i,kind in ipairs({"Walker","Runner","Tank","Berserker","Healer"}) do self.sendButtons[kind]=button(self.attack,kind,UDim2.fromOffset(16,110+(i-1)*48),UDim2.fromOffset(262,41),function() c.action("sendEnemy",{kind=kind}) end,Color3.fromRGB(120,62,63)) end
 label(self.attack,"Energy regenerates only during combat. Tab / Y switches commander view. Core falls: red wins. Timer expires: blue wins.",UDim2.fromOffset(16,355),UDim2.fromOffset(262,46),11)
 self.queue.Visible=false;self.settings.Visible=false;self.attack.Visible=false
 return self
end
function L:updateSettings()
 self.budgetButton.Text="Defender budget: "..self.budget..(self.budget=="Generous" and " ($3,000)" or " ($2,000)")
 self.buildButton.Text="Preparation: "..self.buildTime.." real seconds"
 self.durationButton.Text="Siege survival timer: "..self.duration.." game seconds · speed fixed at 1x"
end
function L:notify(message,ok) self.toast.Text=tostring(message or "");self.toast.TextColor3=ok and gold or Color3.fromRGB(255,151,130);self.toastUntil=os.clock()+4 end
function L:refreshCollection(force)
 local p=self.app and self.app.collection;if not p then return end
 for i,b in ipairs(self.slots) do local u=unit(p,p.loadout[i]);b.Text="SLOT "..i.."\n"..(u and u.kind or "Empty").."\n"..(u and u.mutation~="" and Mutations[u.mutation].name or "Unmutated");b.BackgroundColor3=self.slot==i and Color3.fromRGB(98,87,52) or Color3.fromRGB(47,70,72) end
 local pageCount=math.max(1,math.ceil(#p.units/12));self.page=math.clamp(self.page,1,pageCount);self.pageText.Text="PAGE "..self.page.." / "..pageCount
 local revision=p.revision..":"..self.page
 if self.inventoryRevision~=revision then
  self.inventoryRevision=revision
  local focused=Gui.SelectedObject and Gui.SelectedObject:IsDescendantOf(self.unitList)
  self.unitList:ClearAllChildren()
  for i=(self.page-1)*12+1,math.min(#p.units,self.page*12) do local u=p.units[i]
   local b=button(self.unitList,u.kind.." · "..u.id.."\n"..(u.mutation~="" and Mutations[u.mutation].name or "Unmutated"),UDim2.fromOffset(0,(i-(self.page-1)*12-1)*78),UDim2.fromOffset(352,71),function() self.selected=u.id;self:refreshCollection(true) end)
   b.TextXAlignment=Enum.TextXAlignment.Right;Portrait.add(b,u.kind,UDim2.fromOffset(2,2),UDim2.fromOffset(65,65))
  end;self.unitList.CanvasPosition=Vector2.zero;self.unitList.CanvasSize=UDim2.fromOffset(0,math.min(12,#p.units-(self.page-1)*12)*78)
  if focused then Gui.SelectedObject=self.equipButton end
 end
 local u=self.selected and unit(p,self.selected)
 if not u and p.units[1] then self.selected=p.units[1].id;u=p.units[1] end
 self.unitTitle.Text=u and (u.kind.." · "..u.id) or "Select a unit"
 self.unitInfo.Text=u and ((u.mutation~="" and Mutations[u.mutation].description or "No mutation. Applying one consumes a talent chart.").."\nOne mutation per unit. Replacing it consumes another chart.") or ""
 local base=u and self.c.defs[u.kind];local locked=self.app.queued or self.app.screen=="Match"
 for id,b in pairs(self.mutationButtons) do local d=Mutations[id];enabled(b,u~=nil and p.charts>0 and u.mutation~=id and not locked and (not d.combatOnly or (base and (base.Damage or base.SummonDamage))~=nil)) end
 self.equipButton.Text="EQUIP SELECTED UNIT TO SLOT "..self.slot;enabled(self.equipButton,u~=nil and not locked)
 enabled(self.buyRecruit,not locked and p.coins>=Catalog.RecruitCost and #p.units<Catalog.InventoryLimit);enabled(self.buyCrate,not locked and p.coins>=Catalog.CrateCost and #p.units<Catalog.InventoryLimit);enabled(self.buyChart,not locked and p.coins>=Catalog.ChartCost)
 self.recruitButton.Text="Tower: "..Catalog.Active[self.recruit].." (change)"
end
function L:sync(app,state)
 self.app=app;local playing=app.screen=="Match";local attacking=playing and app.role=="Attacker"
 self.header.Visible=not playing;self.hint.Visible=not playing;self.returnButton.Visible=playing;self.attack.Visible=attacking
 self.returnButton.Text=(state.phase=="Victory" or state.phase=="Defeat") and "RETURN TO LOBBY" or "FORFEIT & LOBBY"
 self.save.Text=app.saveStatus or ""
 local p=app.collection;self.balance.Text=p and (p.coins.." Forge Coins  ·  "..p.charts.." talent charts  ·  "..#p.units.." owned units / 6 slots") or "Loading your inventory…"
 self.hintText.Text=(app.lastResult and app.lastResult.."\n" or "")..(app.arenaBusy and "Battlefield occupied. Collection workshop remains open." or "01 SOLO WAVES     02 RED / BLUE SIEGE     03 COLLECTION\nWalk onto a platform. One active battlefield per server.")
 local opened=app.inventoryOpen and not playing and p~=nil
 if opened and not self.inventory.Visible and self.c.camera.gamepad then Gui.SelectedObject=self.closeButton end
 self.inventory.Visible=opened;if not opened then self.roadmap.Visible=false end
 if opened then self:refreshCollection(false) end
 local r=app.room;self.queue.Visible=not playing and r~=nil and not opened;self.settings.Visible=not playing and r~=nil and r.host==self.c.player.UserId and r.status=="Configuring" and not opened
 if r then
  self.queueText.Text="SIEGE · "..string.upper(r.status).."\nHost: "..name(r.host).."\n\nRED: "..name(r.attacker).."\nBLUE: "..name(r.defender).."\n\n"..r.settings.budget.." · "..r.settings.buildTime.."s prep / "..r.settings.duration.."s siege\n"..(r.status=="Configuring" and "Joining locked until host confirms." or "Step off/on the other side, then both Ready.")
  self.readyButton.Text=r.ready[self.c.player.UserId] and "UNREADY" or "READY";enabled(self.readyButton,r.status=="Open" and r.member)
 end
 if attacking and state.siege then local s=state.siege
  self.attackText.Text="RED · ATTACK COMMAND\nEnergy "..s.energy.." / "..s.energyCap.." · Core "..math.ceil(state.health).." HP\n"..(state.phase=="Preparation" and "Prep "..math.ceil(s.buildRemaining).."s" or "Remaining "..math.ceil(s.remaining).."s")
  if state.phase=="Victory" or state.phase=="Defeat" then self.attackText.Text=state.phase=="Defeat" and "RED VICTORY\nThe core has fallen." or "BLUE VICTORY\nThe defenders held the core." end
  for kind,b in pairs(self.sendButtons) do b.Text="SEND "..string.upper(kind).." · "..s.prices[kind].." energy";enabled(b,state.phase=="Combat" and s.energy>=s.prices[kind]) end
 end
end
function L:focus()
 if Gui.SelectedObject then Gui.SelectedObject=nil
 elseif self.roadmap.Visible then Gui.SelectedObject=self.roadmapClose
 elseif self.inventory.Visible then Gui.SelectedObject=self.closeButton
 elseif self.settings.Visible then Gui.SelectedObject=self.budgetButton
 elseif self.attack.Visible then Gui.SelectedObject=self.sendButtons.Walker
 elseif self.queue.Visible and self.readyButton.Selectable then Gui.SelectedObject=self.readyButton
 else Gui.SelectedObject=self.workshopButton end
end
function L:cancel()
 if self.roadmap.Visible then self.roadmap.Visible=false
 elseif self.inventory.Visible then self.c.action("inventoryClose",{})
 else return false end
 Gui.SelectedObject=nil;return true
end
function L:update()
 local size=workspace.CurrentCamera.ViewportSize;self.scale.Scale=math.clamp(math.min(size.X/1280,size.Y/760),.55,1.1)
 if self.toastUntil and os.clock()>self.toastUntil then self.toast.Text="";self.toastUntil=nil end
end
return L
