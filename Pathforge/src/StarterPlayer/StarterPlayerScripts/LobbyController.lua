-- Separate hub screens. All ownership, currency, proximity and match locks are server-owned.
local Players=game:GetService("Players");local Gui=game:GetService("GuiService")
local Shared=game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Catalog=require(Shared:WaitForChild("CollectionDefinitions"));local Mutations=require(Shared:WaitForChild("MutationDefinitions"))
local Guide=require(Shared:WaitForChild("TowerGuide"));local Query=require(Shared:WaitForChild("InventoryQuery"))
local Portrait=require(script.Parent.PortraitController);local Style=require(script.Parent.UIStyle)
local panel,label,button,enabled=Style.panel,Style.text,Style.button,Style.enabled;local colors=Style.colors
local L={};L.__index=L
local function unit(profile,id) for _,u in ipairs(profile.units) do if u.id==id then return u end end end
local function name(id) local p=id and Players:GetPlayerByUserId(id);return p and p.DisplayName or (id and tostring(id) or "Open seat") end
local function mutationName(u) return u and u.mutation~="" and Mutations[u.mutation].name or "Normal" end
local function cycle(list,value) return list[((table.find(list,value) or 0)%#list)+1] end
local function preview(host,kind,size)
 host:ClearAllChildren();if not kind then return end
 local p=Portrait.add(host,kind,UDim2.fromOffset(0,0),size);p.Name="SelectedTowerPreview";return p
end
function L.new(c)
 local self=setmetatable({c=c,filter="All",kindFilter="All",mutationFilter="All",sort="Newest",search="",budget="Standard",buildTime=60,duration=180,cardModels={},mutationIDs={}},L)
 for id in pairs(Mutations) do table.insert(self.mutationIDs,id) end;table.sort(self.mutationIDs)
 local g=Instance.new("ScreenGui");g.Name="PathforgeLobbyHUD";g.ResetOnSpawn=false;g.DisplayOrder=30;g.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;g.Parent=c.player:WaitForChild("PlayerGui");self.gui=g
 local scale=Instance.new("UIScale");scale.Parent=g;self.scale=scale
 self.inventoryButton=button(g,"INVENTORY",UDim2.fromOffset(14,128),UDim2.fromOffset(140,38),function() c.action("inventoryOpen",{}) end)
 self.returnButton=button(g,"FORFEIT & LOBBY",UDim2.new(1,-184,0,77),UDim2.fromOffset(168,30),function() c.action("lobbyReturn",{}) end,colors.danger);self.returnButton.Visible=false
 self.header=panel(g,"HubHeader",UDim2.fromOffset(16,12),UDim2.new(1,-32,0,78))
 label(self.header,"PATHFORGE",UDim2.fromOffset(16,8),UDim2.fromOffset(200,25),21)
 self.balance=label(self.header,"Loading collection",UDim2.fromOffset(16,40),UDim2.fromOffset(680,22),12,colors.muted)
 self.save=label(self.header,"",UDim2.new(1,-345,0,12),UDim2.fromOffset(326,47),11,colors.muted)
 self.hint=label(g,"Battle Portal  /  Loadout Hall  /  Mutation Shrine  /  Recruitment Workshop",UDim2.new(.5,-430,1,-54),UDim2.fromOffset(860,36),12,colors.muted);self.hint.TextXAlignment=Enum.TextXAlignment.Center
 self.toast=label(g,"",UDim2.new(.5,-360,0,96),UDim2.fromOffset(720,38),13,colors.text);self.toast.TextXAlignment=Enum.TextXAlignment.Center;self.toast.Position=UDim2.new(.5,-360,1,-40);self.toast.Size=UDim2.fromOffset(720,30);self.toast.ZIndex=40;self.toast.Visible=false;self.toast.BackgroundColor3=colors.surface;self.toast.BackgroundTransparency=.06
 self.screens={}
 local function screen(key,title,w,h)
  local f=panel(g,key,UDim2.new(.5,-w/2,.5,-h/2),UDim2.fromOffset(w,h));f.Visible=false;self.screens[key]=f
  label(f,title,UDim2.fromOffset(18,12),UDim2.fromOffset(w-160,32),22)
  local close=button(f,"CLOSE / B",UDim2.fromOffset(w-125,14),UDim2.fromOffset(108,30),function() c.action("menuClose",{});Gui.SelectedObject=nil end)
  return f,close
 end
 self.inventory,self.closeButton=screen("Inventory","Inventory / Loadout",1100,680)
 self.inventoryHint=label(self.inventory,"",UDim2.fromOffset(18,51),UDim2.fromOffset(1064,30),11,colors.muted)
 local types={"All"};for _,kind in ipairs(Catalog.Active) do table.insert(types,kind) end
 local mutationFilters={"All","Normal"};for _,id in ipairs(self.mutationIDs) do table.insert(mutationFilters,id) end
 self.filterButton=button(self.inventory,"",UDim2.fromOffset(18,91),UDim2.fromOffset(155,32),function() self.filter=cycle({"All","Equipped","Favorites","Locked"},self.filter);self:refreshCollection(true) end)
 self.typeButton=button(self.inventory,"",UDim2.fromOffset(181,91),UDim2.fromOffset(188,32),function() self.kindFilter=cycle(types,self.kindFilter);self:refreshCollection(true) end)
 self.mutationFilterButton=button(self.inventory,"",UDim2.fromOffset(377,91),UDim2.fromOffset(220,32),function() self.mutationFilter=cycle(mutationFilters,self.mutationFilter);self:refreshCollection(true) end)
 self.sortButton=button(self.inventory,"",UDim2.fromOffset(605,91),UDim2.fromOffset(170,32),function() self.sort=cycle({"Newest","Oldest","Name","Mutation"},self.sort);self:refreshCollection(true) end)
 local search=Instance.new("TextBox");search.Name="UnitSearch";search.Position=UDim2.fromOffset(783,91);search.Size=UDim2.fromOffset(299,32);search.Text="";search.PlaceholderText="Search tower, ID or mutation";search.ClearTextOnFocus=false;search.Font=Enum.Font.GothamMedium;search.TextSize=12;search.TextColor3=colors.text;search.PlaceholderColor3=colors.muted;search.BackgroundColor3=colors.surface;search.BorderSizePixel=0;search.Parent=self.inventory;self.searchBox=search
 search:GetPropertyChangedSignal("Text"):Connect(function() self.search=search.Text;self:refreshCollection(true) end)
 self.resultCount=label(self.inventory,"",UDim2.fromOffset(18,129),UDim2.fromOffset(320,22),11,colors.muted)
 button(self.inventory,"RESET FILTERS",UDim2.fromOffset(345,129),UDim2.fromOffset(105,22),function() self.filter="All";self.kindFilter="All";self.mutationFilter="All";self.sort="Newest";self.search="";self.searchBox.Text="";self:refreshCollection(true) end)
 self.unitList=Style.scroll(self.inventory,"OwnedUnits",UDim2.fromOffset(18,156),UDim2.fromOffset(432,452))
 local grid=Instance.new("UIGridLayout");grid.Name="OwnedUnitGrid";grid.CellSize=UDim2.fromOffset(100,120);grid.CellPadding=UDim2.fromOffset(8,8);grid.FillDirectionMaxCells=4;grid.SortOrder=Enum.SortOrder.LayoutOrder;grid.Parent=self.unitList;self.unitGrid=grid
 self.unitList:GetPropertyChangedSignal("CanvasPosition"):Connect(function() self:refreshPortraits() end)
 self.previewHost=Instance.new("Frame");self.previewHost.Name="SelectedTowerModel";self.previewHost.BackgroundColor3=colors.surface;self.previewHost.BorderSizePixel=0;self.previewHost.Position=UDim2.fromOffset(468,156);self.previewHost.Size=UDim2.fromOffset(216,230);self.previewHost.Parent=self.inventory
 self.unitTitle=label(self.inventory,"Select a unit",UDim2.fromOffset(468,397),UDim2.fromOffset(216,33),18)
 self.unitIdentity=label(self.inventory,"",UDim2.fromOffset(468,437),UDim2.fromOffset(216,42),12,colors.muted)
 self.unitMutation=label(self.inventory,"",UDim2.fromOffset(468,485),UDim2.fromOffset(216,100),12);self.unitMutation.TextYAlignment=Enum.TextYAlignment.Top
 label(self.inventory,"Base stats",UDim2.fromOffset(706,132),UDim2.fromOffset(376,23),14)
 self.unitInfo=label(self.inventory,"",UDim2.fromOffset(706,156),UDim2.fromOffset(376,102),12,colors.muted);self.unitInfo.TextYAlignment=Enum.TextYAlignment.Top
 self.statsScroll=Style.scroll(self.inventory,"BaseStats",UDim2.fromOffset(706,267),UDim2.fromOffset(376,341));self.statsScroll.Selectable=true
 self.equipButton=button(self.inventory,"EQUIP",UDim2.fromOffset(468,623),UDim2.fromOffset(198,38),function() self:openEquip() end,colors.selected)
 self.favoriteButton=button(self.inventory,"FAVORITE",UDim2.fromOffset(674,623),UDim2.fromOffset(198,38),function() local u=self:current();if u then c.action("favorite",{unitID=u.id,active=not u.favorite}) end end)
 self.lockButton=button(self.inventory,"LOCK",UDim2.fromOffset(880,623),UDim2.fromOffset(202,38),function() local u=self:current();if u then c.action("lockUnit",{unitID=u.id,active=not u.locked}) end end)
 label(self.inventory,"Mutations: visit the Shrine. New units: visit Recruitment. Match levels reset each run.",UDim2.fromOffset(18,615),UDim2.fromOffset(432,50),11,colors.muted)
 self.equipPopup=panel(self.inventory,"EquipOverlay",UDim2.fromOffset(0,0),UDim2.fromOffset(1100,680));self.equipPopup.ZIndex=20;self.equipPopup.BackgroundTransparency=.12;self.equipPopup.Visible=false
 local picker=panel(self.equipPopup,"LoadoutSlotPicker",UDim2.fromOffset(265,125),UDim2.fromOffset(570,430))
 label(picker,"Choose a loadout slot",UDim2.fromOffset(18,12),UDim2.fromOffset(530,30),20)
 self.equipHelp=label(picker,"",UDim2.fromOffset(18,49),UDim2.fromOffset(530,41),12,colors.muted)
 self.slots={};for i=1,6 do self.slots[i]=button(picker,"",UDim2.fromOffset(18+(i-1)%2*272,102+math.floor((i-1)/2)*80),UDim2.fromOffset(262,70),function() self.pendingSlot=i;self:refreshEquip() end) end
 self.confirmEquip=button(picker,"CONFIRM EQUIP",UDim2.fromOffset(18,359),UDim2.fromOffset(350,44),function() if self.selected and self.pendingSlot then c.action("equip",{unitID=self.selected,slot=self.pendingSlot});self.equipPopup.Visible=false;Gui.SelectedObject=self.equipButton end end,colors.selected)
 button(picker,"CANCEL",UDim2.fromOffset(380,359),UDim2.fromOffset(172,44),function() self.equipPopup.Visible=false;Gui.SelectedObject=self.equipButton end)
 self.mutations,self.mutationClose=screen("Mutation","Mutation Shrine",1040,700)
 self.mutationBalance=label(self.mutations,"",UDim2.fromOffset(18,53),UDim2.fromOffset(1000,31),12,colors.muted)
 self.talentList=Style.scroll(self.mutations,"MutationUnits",UDim2.fromOffset(18,100),UDim2.fromOffset(258,566))
 self.talentPreview=Instance.new("Frame");self.talentPreview.BackgroundTransparency=1;self.talentPreview.Position=UDim2.fromOffset(300,100);self.talentPreview.Size=UDim2.fromOffset(160,150);self.talentPreview.Parent=self.mutations
 self.talentInfo=label(self.mutations,"",UDim2.fromOffset(477,102),UDim2.fromOffset(544,144),13);self.talentInfo.TextYAlignment=Enum.TextYAlignment.Top
 self.mutationButtons={};for i,id in ipairs(self.mutationIDs) do local d=Mutations[id]
  self.mutationButtons[id]=button(self.mutations,d.name.."\n"..d.description,UDim2.fromOffset(300+(i-1)%2*365,262+math.floor((i-1)/2)*64),UDim2.fromOffset(352,56),function() self.chosenMutation=id;self:refreshMutations() end)
 end
 self.applyMutation=button(self.mutations,"CHOOSE A MUTATION",UDim2.fromOffset(300,526),UDim2.fromOffset(352,38),function() if self.talentUnitID and self.chosenMutation then c.action("mutate",{unitID=self.talentUnitID,mutation=self.chosenMutation}) end end,colors.selected)
 self.rerollMutation=button(self.mutations,"REROLL RANDOMLY · 1 CHART",UDim2.fromOffset(665,526),UDim2.fromOffset(352,38),function() if self.talentUnitID then c.action("rerollMutation",{unitID=self.talentUnitID}) end end)
 self.swapTarget=button(self.mutations,"",UDim2.fromOffset(300,575),UDim2.fromOffset(352,38),function()
  local p=self.app and self.app.collection;if not p then return end
  local ids={};for _,u in ipairs(p.units) do if u.id~=self.talentUnitID then table.insert(ids,u.id) end end
  if #ids>0 then self.swapID=cycle(ids,self.swapID);self:refreshMutations() end
 end)
 self.swapMutation=button(self.mutations,"SWAP MUTATIONS · 1 CHART",UDim2.fromOffset(665,575),UDim2.fromOffset(352,38),function() if self.swapID and self.talentUnitID then c.action("swapMutation",{unitID=self.talentUnitID,otherID=self.swapID}) end end)
 self.clearMutation=button(self.mutations,"CLEAR MUTATION · FREE",UDim2.fromOffset(300,625),UDim2.fromOffset(352,38),function() if self.talentUnitID then c.action("clearMutation",{unitID=self.talentUnitID}) end end)
 self.buyChart=button(self.mutations,"BUY CHART · "..Catalog.ChartCost.." COINS",UDim2.fromOffset(665,625),UDim2.fromOffset(352,38),function() c.action("chart",{}) end)
 self.recruitment,self.recruitClose=screen("Recruit","Recruitment Workshop",920,640)
 self.recruitBalance=label(self.recruitment,"",UDim2.fromOffset(18,53),UDim2.fromOffset(880,34),12,colors.muted)
 self.recruitChoices={};for i,kind in ipairs(Catalog.Active) do self.recruitChoices[kind]=button(self.recruitment,kind,UDim2.fromOffset(18+(i-1)%2*192,106+math.floor((i-1)/2)*88),UDim2.fromOffset(182,78),function() self.recruitKind=kind;self:refreshRecruit() end);Portrait.add(self.recruitChoices[kind],kind,UDim2.fromOffset(58,0),UDim2.fromOffset(66,51));self.recruitChoices[kind].TextYAlignment=Enum.TextYAlignment.Bottom end
 self.recruitKind=Catalog.Active[1]
 self.recruitPreview=Instance.new("Frame");self.recruitPreview.BackgroundColor3=colors.surface;self.recruitPreview.BorderSizePixel=0;self.recruitPreview.Position=UDim2.fromOffset(426,106);self.recruitPreview.Size=UDim2.fromOffset(230,230);self.recruitPreview.Parent=self.recruitment
 self.recruitInfo=label(self.recruitment,"",UDim2.fromOffset(674,106),UDim2.fromOffset(225,230),13);self.recruitInfo.TextYAlignment=Enum.TextYAlignment.Top
 self.receipt=label(self.recruitment,"",UDim2.fromOffset(426,350),UDim2.fromOffset(473,65),13,colors.accent)
 self.buyRecruit=button(self.recruitment,"",UDim2.fromOffset(426,438),UDim2.fromOffset(473,42),function() c.action("recruit",{kind=self.recruitKind}) end,colors.selected)
 self.buyCrate=button(self.recruitment,"OPEN RANDOM CRATE · "..Catalog.CrateCost.." COINS",UDim2.fromOffset(426,492),UDim2.fromOffset(473,42),function() c.action("crate",{}) end)
 label(self.recruitment,"10 equal outcomes · 1/10 each · duplicates are separate units",UDim2.fromOffset(426,541),UDim2.fromOffset(473,34),11,colors.muted)
 self.viewRecruited=button(self.recruitment,"VIEW OWNED UNITS",UDim2.fromOffset(426,588),UDim2.fromOffset(473,34),function() local p=self.app and self.app.collection;if p and p.lastRecruit then self.selected=p.lastRecruit.unitID end;c.action("inventoryOpen",{}) end)
 self.catalogueOverlay=panel(self.recruitment,"CatalogueOverlay",UDim2.fromOffset(0,0),UDim2.fromOffset(920,640));self.catalogueOverlay.ZIndex=20;self.catalogueOverlay.Visible=false
 label(self.catalogueOverlay,"Tower catalogue",UDim2.fromOffset(24,16),UDim2.fromOffset(850,32),22)
 local roadmap=Style.scroll(self.catalogueOverlay,"TowerRoadmap",UDim2.fromOffset(24,68),UDim2.fromOffset(872,490))
 for i,d in ipairs(Catalog.Catalogue) do label(roadmap,d.id.." · "..d.role..(table.find(Catalog.Active,d.id) and " · PLAYABLE" or " · PLANNED").."\n"..d.mechanic,UDim2.fromOffset(4,(i-1)*64),UDim2.fromOffset(838,58),13,table.find(Catalog.Active,d.id) and colors.text or colors.muted) end
 roadmap.CanvasSize=UDim2.fromOffset(0,#Catalog.Catalogue*64)
 self.catalogueClose=button(self.catalogueOverlay,"BACK TO RECRUITMENT",UDim2.fromOffset(24,582),UDim2.fromOffset(872,38),function() self.catalogueOverlay.Visible=false;Gui.SelectedObject=self.catalogueButton end)
 self.catalogueButton=button(self.recruitment,"CATALOGUE · "..#Catalog.Catalogue.." TOWERS",UDim2.fromOffset(18,588),UDim2.fromOffset(374,34),function() self.catalogueOverlay.Visible=true;Gui.SelectedObject=self.catalogueClose end)
 self.info,self.infoClose=screen("Info","How to play",700,500)
 label(self.info,"LOADOUT HALL\nInspect owned units and equip up to six different unit IDs. Duplicate kinds are allowed. Favorite and lock units here. Locks protect their mutation.\n\nMUTATION SHRINE\nChoose a mutation using a talent chart, replace it, roll a random compatible alternative or swap two units' mutations. Tradeoffs create different playstyles.\n\nRECRUITMENT WORKSHOP\nSpend earned Forge Coins. Crates give one random tower; direct recruitment guarantees your choice. All ten playable towers have equal crate odds.\n\nBATTLE PORTAL\nGreen starts Solo. Red attacks with energy; blue defends. The first on either duel side confirms settings before others join. Solo waves continue; Auto Skip overlaps waves.",UDim2.fromOffset(22,64),UDim2.fromOffset(656,407),14,colors.muted)
 self.battle,self.battleClose=screen("Battle","Battle Portal",650,380)
 label(self.battle,"SOLO DEFENSE\nStep onto the green pad to enter your normal-wave match. Build first, inspect the chosen entry, then press Start Run.\n\nSIEGE DUEL\nRed: spend energy to send enemies. Blue: defend the Core. Step on either side to host; confirm settings before anyone else can join. Both players must Ready.\n\nCo-op is planned for a future update.",UDim2.fromOffset(22,65),UDim2.fromOffset(606,287),15,colors.muted)
 self.queue=panel(g,"SiegeQueue",UDim2.new(1,-328,.5,-150),UDim2.fromOffset(312,300));self.queue.Visible=false
 self.queueText=label(self.queue,"",UDim2.fromOffset(16,12),UDim2.fromOffset(280,205),13)
 self.readyButton=button(self.queue,"READY",UDim2.fromOffset(14,228),UDim2.fromOffset(136,44),function() c.action("ready",{}) end)
 button(self.queue,"LEAVE QUEUE",UDim2.fromOffset(160,228),UDim2.fromOffset(138,44),function() c.action("leaveQueue",{}) end)
 self.settings=panel(g,"HostSettings",UDim2.new(.5,-285,.5,-200),UDim2.fromOffset(570,400));self.settings.Visible=false
 label(self.settings,"Siege settings",UDim2.fromOffset(24,16),UDim2.fromOffset(522,35),22)
 label(self.settings,"Joining stays locked until you confirm. One player per side.",UDim2.fromOffset(24,62),UDim2.fromOffset(522,47),13,colors.muted)
 self.budgetButton=button(self.settings,"",UDim2.fromOffset(24,132),UDim2.fromOffset(522,45),function() self.budget=cycle({"Standard","Generous"},self.budget);self:updateSettings() end)
 self.buildButton=button(self.settings,"",UDim2.fromOffset(24,190),UDim2.fromOffset(522,45),function() self.buildTime=cycle({30,60,90},self.buildTime);self:updateSettings() end)
 self.durationButton=button(self.settings,"",UDim2.fromOffset(24,248),UDim2.fromOffset(522,45),function() self.duration=cycle({120,180,240},self.duration);self:updateSettings() end)
 button(self.settings,"CONFIRM SETTINGS / OPEN JOINING",UDim2.fromOffset(24,324),UDim2.fromOffset(522,48),function() c.action("settings",{budget=self.budget,buildTime=self.buildTime,duration=self.duration}) end,colors.selected)
 self:updateSettings()
 self.attack=panel(g,"AttackCommander",UDim2.fromOffset(18,180),UDim2.fromOffset(294,410));self.attack.Visible=false
 self.attackText=label(self.attack,"",UDim2.fromOffset(16,13),UDim2.fromOffset(262,85),15)
 self.sendButtons={};for i,kind in ipairs({"Walker","Runner","Tank","Berserker","Healer"}) do self.sendButtons[kind]=button(self.attack,kind,UDim2.fromOffset(16,110+(i-1)*48),UDim2.fromOffset(262,41),function() c.action("sendEnemy",{kind=kind}) end) end
 label(self.attack,"Energy regenerates during combat. Tab / Y changes camera. Core falls: red wins. Timer expires: blue wins.",UDim2.fromOffset(16,355),UDim2.fromOffset(262,46),11,colors.muted)
 return self
end
function L:current() local p=self.app and self.app.collection;return p and unit(p,self.selected) end
function L:locked() return not self.app or self.app.queued or self.app.screen=="Match" end
function L:isModal() for _,screen in pairs(self.screens) do if screen.Visible then return true end end;return false end
function L:updateSettings()
 self.budgetButton.Text="Defender budget: "..self.budget..(self.budget=="Generous" and " ($3,000)" or " ($2,000)")
 self.buildButton.Text="Preparation: "..self.buildTime.." real seconds";self.durationButton.Text="Survival: "..self.duration.." game seconds · fixed 1x"
end
function L:notify(message,ok) self.toast.Visible=true;self.toast.Text=tostring(message or "");self.toast.TextColor3=ok and colors.text or Color3.fromRGB(238,161,156);self.toastUntil=os.clock()+4 end
function L:renderBaseStats(kind)
 if self.statsKind==kind then return end;self.statsKind=kind;self.statsScroll:ClearAllChildren();self.statRows={}
 local y=0;label(self.statsScroll,"NORMAL BASE · before mutations, upgrades and mounting",UDim2.fromOffset(4,y),UDim2.fromOffset(358,34),10,colors.muted);y+=40
 for _,entry in ipairs(Guide.entries(kind)) do self.statRows[entry.key]=label(self.statsScroll,entry.name.."    "..entry.text,UDim2.fromOffset(4,y),UDim2.fromOffset(358,24),12);y+=25 end
 local roster=Guide.roster(kind)
 if #roster>0 then label(self.statsScroll,"Core troop roster · base values",UDim2.fromOffset(4,y+6),UDim2.fromOffset(358,24),12,colors.accent);y+=38
  for _,u in ipairs(roster) do label(self.statsScroll,u.name.." · "..Guide.number(u.health).." HP · armour "..u.armour.."\nDamage "..Guide.number(u.damage).." · "..Guide.number(u.attackSpeed).." attacks/s\nRange "..Guide.number(u.range).." studs · speed "..Guide.number(u.speed),UDim2.fromOffset(4,y),UDim2.fromOffset(358,66),11);y+=70 end
 end
 self.statsScroll.CanvasSize=UDim2.fromOffset(0,y);self.statsScroll.CanvasPosition=Vector2.zero
end
function L:refreshPortraits()
 if not self.filtered then return end
 local y=self.unitList.CanvasPosition and self.unitList.CanvasPosition.Y or 0
 local first=math.max(1,math.floor(y/128)*4-3);local last=math.min(#self.filtered,first+23)
 for id,p in pairs(self.cardModels) do local index=self.cardIndices and self.cardIndices[id];if not index or index<first or index>last then p:Destroy();self.cardModels[id]=nil end end
 for i=first,last do local u=self.filtered[i];local b=self.unitCards and self.unitCards[u.id]
  if b and not self.cardModels[u.id] then self.cardModels[u.id]=Portrait.add(b,u.kind,UDim2.fromOffset(14,5),UDim2.fromOffset(72,66)) end
 end
end
function L:refreshCollection(force)
 local p=self.app and self.app.collection;if not p then return end;local locked=self:locked()
 self.inventoryHint.Text=locked and "View only during a queue or match. Return to the lobby to edit. Combat continues while open." or "Inspect a unit, then Equip to choose a slot. Favorites and locks are saved per owned unit."
 self.filterButton.Text="Show: "..self.filter;self.typeButton.Text="Type: "..self.kindFilter;self.mutationFilterButton.Text="Mutation: "..(Mutations[self.mutationFilter] and Mutations[self.mutationFilter].name or self.mutationFilter);self.sortButton.Text="Sort: "..self.sort
 local key=p.revision..":"..self.filter..":"..self.kindFilter..":"..self.mutationFilter..":"..self.sort..":"..self.search
 if self.inventoryRevision~=key then
  self.inventoryRevision=key
  local focused=Gui.SelectedObject and Gui.SelectedObject:IsDescendantOf(self.unitList);local focusName=focused and Gui.SelectedObject.Name
  for _,v in ipairs(self.unitList:GetChildren()) do if v:IsA("TextButton") then v:Destroy() end end
  self.cardModels={};self.unitCards={};self.cardIndices={};self.filtered=Query.select(p,{filter=self.filter,kind=self.kindFilter,mutation=self.mutationFilter,sort=self.sort,search=self.search})
  for i,u in ipairs(self.filtered) do
   local b=button(self.unitList,u.kind.."\n"..u.id..(u.favorite and " · FAV" or "")..(u.locked and " · LOCK" or ""),UDim2.fromOffset(0,0),UDim2.fromOffset(100,120),function() self.selected=u.id;self:refreshCollection(true) end)
   b.Name="Unit_"..u.id;b.LayoutOrder=i;b.TextYAlignment=Enum.TextYAlignment.Bottom;b.TextSize=10;self.unitCards[u.id]=b;self.cardIndices[u.id]=i
   Style.badge(b,u.mutation,UDim2.fromOffset(71,3))
   local tip=label(b,mutationName(u),UDim2.fromOffset(3,70),UDim2.fromOffset(94,18),9,colors.muted);tip.Visible=false
   b.MouseEnter:Connect(function() tip.Visible=true end);b.MouseLeave:Connect(function() tip.Visible=false end)
   for slot,id in ipairs(p.loadout) do if id==u.id then label(b,"S"..slot,UDim2.fromOffset(3,3),UDim2.fromOffset(22,18),10,colors.text) end end
  end
  self.unitList.CanvasSize=UDim2.fromOffset(0,math.ceil(#self.filtered/4)*128);self.unitList.CanvasPosition=Vector2.zero
  if focused then Gui.SelectedObject=self.unitCards[focusName:sub(6)] or self.equipButton end
 end
 self.resultCount.Text=#(self.filtered or {}).." shown / "..#p.units.." owned"..(#(self.filtered or {})==0 and " · no matches" or "")
 local u=self:current();if not u and p.units[1] then self.selected=p.units[1].id;u=p.units[1] end
 for id,b in pairs(self.unitCards or {}) do b.BackgroundColor3=id==self.selected and colors.selected or colors.button end
 self.unitTitle.Text=u and u.kind or "Select a unit";local slot=nil;for i,id in ipairs(p.loadout) do if u and id==u.id then slot=i end end
 self.unitIdentity.Text=u and (u.id.." · "..(slot and "Equipped in slot "..slot or "Not equipped")..(u.locked and "\nMutation locked" or "")) or ""
 self.unitInfo.Text=u and Guide.descriptions[u.kind] or ""
 self.unitMutation.Text=u and ("Mutation: "..mutationName(u)..(u.mutation~="" and ("\n"..Mutations[u.mutation].description) or "\nVisit the Mutation Shrine to apply a talent.")) or ""
 if u and self.previewKind~=u.kind then self.previewKind=u.kind;self.unitPreview=preview(self.previewHost,u.kind,UDim2.fromOffset(216,230)) end
 self:renderBaseStats(u and u.kind);self:refreshPortraits()
 self.favoriteButton.Text=u and u.favorite and "UNFAVORITE" or "FAVORITE";self.lockButton.Text=u and u.locked and "UNLOCK" or "LOCK MUTATION"
 enabled(self.equipButton,u~=nil and not locked);enabled(self.favoriteButton,u~=nil and not locked);enabled(self.lockButton,u~=nil and not locked)
 if self.equipPopup.Visible then if locked then self.equipPopup.Visible=false else self:refreshEquip() end end
end
function L:openEquip()
 if self:locked() or not self:current() then return end
 self.pendingSlot=nil;self.equipPopup.Visible=true;self:refreshEquip();Gui.SelectedObject=self.slots[1]
end
function L:refreshEquip()
 local p=self.app.collection;local selected=self:current()
 self.equipHelp.Text=(selected and (selected.kind.." · "..selected.id.." · "..mutationName(selected)) or "Select a unit").."\nAn already equipped ID swaps slots; duplicate kinds use different IDs."
 for i,b in ipairs(self.slots) do local u=unit(p,p.loadout[i]);b.Text="SLOT "..i.."\n"..(u and u.kind.." · "..u.id or "Empty").."\n"..mutationName(u);b.BackgroundColor3=self.pendingSlot==i and colors.selected or colors.button end
 self.confirmEquip.Text=self.pendingSlot and "CONFIRM EQUIP TO SLOT "..self.pendingSlot or "SELECT A SLOT";enabled(self.confirmEquip,self.pendingSlot~=nil and not self:locked())
end
function L:refreshMutations()
 local p=self.app and self.app.collection;if not p then return end
 if not unit(p,self.talentUnitID) then self.talentUnitID=self.selected or p.units[1].id end
 local u=unit(p,self.talentUnitID);if not u then u=p.units[1];self.talentUnitID=u.id end
 self.mutationBalance.Text=p.charts.." talent charts · "..p.coins.." Forge Coins"..(self:locked() and " · View only while queued" or " · Chosen mutations cost 1 chart; replacement does not stack")
 if self.talentRevision~=p.revision then
  self.talentRevision=p.revision;self.talentList:ClearAllChildren();self.talentButtons={}
  for i,v in ipairs(p.units) do local b=button(self.talentList,v.kind.." · "..v.id.."\n"..mutationName(v)..(v.locked and " · LOCKED" or ""),UDim2.fromOffset(0,(i-1)*57),UDim2.fromOffset(248,50),function() self.talentUnitID=v.id;self.chosenMutation=nil;self.swapID=nil;self:refreshMutations() end);self.talentButtons[v.id]=b end
  self.talentList.CanvasSize=UDim2.fromOffset(0,#p.units*57)
 end
 for id,b in pairs(self.talentButtons or {}) do b.BackgroundColor3=id==u.id and colors.selected or colors.button end
 if self.talentKind~=u.kind then self.talentKind=u.kind;preview(self.talentPreview,u.kind,UDim2.fromOffset(160,150)) end
 self.talentInfo.Text=u.kind.." · "..u.id..(u.locked and " · LOCKED" or "").."\nCurrent: "..mutationName(u).."\n"..(u.mutation~="" and Mutations[u.mutation].description or "Normal unit. Choose a mutation below.").."\nLocked units must be unlocked in the Loadout Hall."
 local editable=not self:locked() and not u.locked
 local base=self.c.defs[u.kind]
 for id,b in pairs(self.mutationButtons) do local d=Mutations[id];local compatible=not d.combatOnly or base.Damage~=nil or base.SummonDamage~=nil;enabled(b,editable and compatible);b.BackgroundColor3=self.chosenMutation==id and colors.selected or colors.button end
 self.applyMutation.Text=self.chosenMutation and "APPLY "..string.upper(Mutations[self.chosenMutation].name).." · 1 CHART" or "CHOOSE A MUTATION"
 enabled(self.applyMutation,editable and p.charts>0 and self.chosenMutation~=nil and self.chosenMutation~=u.mutation)
 enabled(self.rerollMutation,editable and p.charts>0);enabled(self.clearMutation,editable and u.mutation~="")
 local other=self.swapID and unit(p,self.swapID);if other and other.id==u.id then self.swapID=nil;other=nil end
 self.swapTarget.Text=other and ("Swap with: "..other.kind.." · "..other.id.."\n"..mutationName(other).." (click to change)") or "Choose swap partner (click)"
 local function compatible(v,id) local d=Mutations[id];local b=self.c.defs[v.kind];return id=="" or d and (not d.combatOnly or b.Damage~=nil or b.SummonDamage~=nil) end
 enabled(self.swapMutation,editable and p.charts>0 and other~=nil and not other.locked and u.mutation~=other.mutation and compatible(u,other.mutation) and compatible(other,u.mutation))
 enabled(self.buyChart,not self:locked() and p.coins>=Catalog.ChartCost and p.charts<10000)
end
function L:refreshRecruit()
 local p=self.app and self.app.collection;if not p then return end
 local receipt=p.lastRecruit
 if receipt and self.receiptVersion~=receipt.revision then self.receiptVersion=receipt.revision;self.recruitKind=receipt.kind end
 local kind=self.recruitKind;self.recruitBalance.Text=p.coins.." Forge Coins · "..#p.units.." / "..Catalog.InventoryLimit.." units"..(self:locked() and " · View only while queued" or "")
 if self.recruitPreviewKind~=kind then self.recruitPreviewKind=kind;preview(self.recruitPreview,kind,UDim2.fromOffset(230,230)) end
 self.recruitInfo.Text=kind.."\n\n"..Guide.descriptions[kind]
 self.receipt.Text=receipt and ("Obtained: "..receipt.kind.." · "..receipt.unitID.."\nA new independent unit; no mutation applied.") or "Crates give one random tower. Duplicate towers stay as separate owned units."
 self.buyRecruit.Text="RECRUIT "..string.upper(kind).." · "..Catalog.RecruitCost.." COINS"
 enabled(self.buyRecruit,not self:locked() and p.coins>=Catalog.RecruitCost and #p.units<Catalog.InventoryLimit);enabled(self.buyCrate,not self:locked() and p.coins>=Catalog.CrateCost and #p.units<Catalog.InventoryLimit)
 for id,b in pairs(self.recruitChoices) do b.BackgroundColor3=id==kind and colors.selected or colors.button end
end
function L:sync(app,state)
 local wasOpen=self:isModal();self.app=app;local playing=app.screen=="Match";local attacking=playing and app.role=="Attacker"
 local menu=app.menu or (app.inventoryOpen and "Inventory" or nil);local p=app.collection
 for key,f in pairs(self.screens) do f.Visible=menu==key and p~=nil end
 local opened=self:isModal();self.inventoryButton.Visible=not opened;enabled(self.inventoryButton,p~=nil)
 self.header.Visible=not playing and not opened;self.hint.Visible=not playing and not opened
 self.returnButton.Visible=playing and not opened;self.returnButton.Text=(state.phase=="Victory" or state.phase=="Defeat") and "RETURN TO LOBBY" or "FORFEIT & LOBBY"
 self.save.Text=app.saveStatus or "";self.balance.Text=p and (p.coins.." Forge Coins · "..p.charts.." charts · "..#p.units.." units") or "Loading collection"
 self.c.ui.gui.Enabled=playing and app.role=="Defender" and not opened
 self.c.camera:setUIBlocked(opened)
 if opened and not wasOpen then
  self.c.action("sprint",{active=false});self.c.building:endPlace();if self.c.repairing then self.c.repairHold(nil,false) end;self.c.ui:toggleRadial(false);self.c.ui.choicePanel.Visible=false
  if self.c.input then self.c.input.keys={};self.c.input.stick=Vector2.zero;self.c.input.orbit=Vector2.zero end
  if self.c.camera.controls then self.c.camera.controls:Disable() end
  Gui.SelectedObject=self.c.camera.gamepad and (menu=="Inventory" and self.closeButton or self[menu=="Mutation" and "mutationClose" or menu=="Recruit" and "recruitClose" or menu=="Battle" and "battleClose" or "infoClose"]) or nil
 elseif wasOpen and not opened then
  Gui.SelectedObject=nil;self.equipPopup.Visible=false;self.catalogueOverlay.Visible=false
  if self.c.camera.mode=="Character" and self.c.camera.controls and not (self.c.mini and self.c.mini.active) then self.c.camera.controls:Enable() end
 end
 if self.inventory.Visible then self:refreshCollection(false) elseif self.mutations.Visible then self:refreshMutations() elseif self.recruitment.Visible then self:refreshRecruit() end
 local r=app.room;self.queue.Visible=not playing and r~=nil and not opened;self.settings.Visible=self.queue.Visible and r.host==self.c.player.UserId and r.status=="Configuring"
 if r then
  self.queueText.Text="SIEGE · "..string.upper(r.status).."\nHost: "..name(r.host).."\n\nRED: "..name(r.attacker).."\nBLUE: "..name(r.defender).."\n\n"..r.settings.budget.." · "..r.settings.buildTime.."s prep / "..r.settings.duration.."s siege\n"..(r.status=="Configuring" and "Joining locked until host confirms." or "Both sides must Ready.")
  self.readyButton.Text=r.ready[self.c.player.UserId] and "UNREADY" or "READY";enabled(self.readyButton,r.status=="Open" and r.member)
 end
 self.attack.Visible=attacking and not opened
 if attacking and state.siege then local s=state.siege;self.attackText.Text="RED · ATTACK\nEnergy "..s.energy.." / "..s.energyCap.." · Core "..math.ceil(state.health).." HP\n"..(state.phase=="Preparation" and "Prep "..math.ceil(s.buildRemaining).."s" or "Remaining "..math.ceil(s.remaining).."s")
  if state.phase=="Victory" or state.phase=="Defeat" then self.attackText.Text=state.phase=="Defeat" and "RED VICTORY\nThe Core has fallen." or "BLUE VICTORY\nThe defenders held the Core." end
  for kind,b in pairs(self.sendButtons) do b.Text="SEND "..string.upper(kind).." · "..s.prices[kind].." ENERGY";enabled(b,state.phase=="Combat" and s.energy>=s.prices[kind]) end
 end
end
function L:focus()
 if Gui.SelectedObject then Gui.SelectedObject=nil
 elseif self.equipPopup.Visible then Gui.SelectedObject=self.slots[1]
 elseif self.catalogueOverlay.Visible and self.recruitment.Visible then Gui.SelectedObject=self.catalogueClose
 elseif self.inventory.Visible then Gui.SelectedObject=self.closeButton
 elseif self.mutations.Visible then Gui.SelectedObject=self.mutationClose
 elseif self.recruitment.Visible then Gui.SelectedObject=self.recruitClose
 elseif self.info.Visible then Gui.SelectedObject=self.infoClose
 elseif self.battle.Visible then Gui.SelectedObject=self.battleClose
 elseif self.settings.Visible then Gui.SelectedObject=self.budgetButton
 elseif self.attack.Visible then Gui.SelectedObject=self.sendButtons.Walker
 elseif self.queue.Visible and self.readyButton.Selectable then Gui.SelectedObject=self.readyButton
 else Gui.SelectedObject=self.inventoryButton end
end
function L:cancel()
 if self.catalogueOverlay.Visible and self.recruitment.Visible then self.catalogueOverlay.Visible=false;Gui.SelectedObject=self.catalogueButton
 elseif self.equipPopup.Visible then self.equipPopup.Visible=false;Gui.SelectedObject=self.equipButton
 elseif self:isModal() then self.c.action("menuClose",{});Gui.SelectedObject=nil
 else return false end;return true
end
function L:update()
 local size=workspace.CurrentCamera.ViewportSize;self.scale.Scale=math.min(size.X/1140,size.Y/740,1.1)
 if self.toastUntil and os.clock()>self.toastUntil then self.toast.Text="";self.toast.Visible=false;self.toastUntil=nil end
end
return L
