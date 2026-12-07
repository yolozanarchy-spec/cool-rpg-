"""Run actual client constructors against property-preserving GUI doubles.

This catches Roblox's default TextButton.Text='Button' surviving construction.
It tests labels/actions, not Studio rendering, focus, layout or engine APIs.
"""
from pathlib import Path
import argparse
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument('--luau', default='luau')
args = parser.parse_args()

def literal(text):
    marker = '=' * 8
    assert ']' + marker + ']' not in text
    return '[' + marker + '[\n' + text + '\n]' + marker + ']'

sources = {name: (ROOT / 'src/StarterPlayer/StarterPlayerScripts' / (name + '.lua')).read_text()
           for name in ('UIStyle', 'LobbyController', 'UIController', 'MiniGameController', 'PromptController')}
data = {name: (ROOT / 'src/ReplicatedStorage/Shared' / (name + '.lua')).read_text()
        for name in ('CollectionDefinitions', 'MutationDefinitions', 'TowerDefinitions', 'MilestoneDefinitions', 'Config', 'RoyalUnitDefinitions', 'TowerGuide', 'InventoryQuery', 'BuildingDefinitions')}

harness = r'''
local all={};local Methods={};local Object={}
function Object.__index(o,k) return Methods[k] or o.props[k] end
function Object.__newindex(o,k,v)
 if k=='Parent' then
  local old=o.props.Parent;if old then local i=table.find(old.props.children,o);if i then table.remove(old.props.children,i) end end
  if v then table.insert(v.props.children,o) end
 end
 o.props[k]=v
end
local function signal()
 local s={callbacks={}}
 function s:Connect(fn) table.insert(self.callbacks,fn);return {Disconnect=function() end} end
 function s:Fire(...) for _,fn in ipairs(self.callbacks) do fn(...) end end
 return s
end
local function node(kind)
 local o=setmetatable({props={ClassName=kind,Name=kind,Visible=true,Enabled=true,children={},Activated=signal(),MouseEnter=signal(),MouseLeave=signal(),Text=kind=='TextButton' and 'Button' or ''}},Object)
 table.insert(all,o);return o
end
function Methods:GetPropertyChangedSignal(k)
 local key='signal_'..k;if not self.props[key] then self.props[key]=signal() end;return self.props[key]
end
function Methods:FindFirstChild(name) for _,child in ipairs(self:GetChildren()) do if child.Name==name then return child end end end
function Methods:GetChildren() return table.clone(self.props.children) end
function Methods:IsA(kind) return self.ClassName==kind or kind=='GuiObject' and self.ClassName~='UICorner' and self.ClassName~='UIStroke' end
function Methods:IsDescendantOf(parent) local at=self.Parent;while at do if at==parent then return true end;at=at.Parent end;return false end
function Methods:Destroy() for _,child in ipairs(self:GetChildren()) do child:Destroy() end;self.Parent=nil;self.destroyed=true end
function Methods:ClearAllChildren() for _,child in ipairs(self:GetChildren()) do child:Destroy() end end
function Methods:SetAttribute(k,v) self.props['attr_'..k]=v end
function Methods:GetAttribute(k) return self.props['attr_'..k] end
function Methods:WaitForChild(k) return self[k] end
function Methods:FindFirstChildWhichIsA(kind,recursive)
 for _,child in ipairs(self:GetChildren()) do if child:IsA(kind) then return child end;if recursive then local found=child:FindFirstChildWhichIsA(kind,true);if found then return found end end end
 return nil
end
local function color(...) return {components={...},Lerp=function(self) return self end} end
local color3={new=color,fromRGB=color}
local function tuple(...) return {...} end
local enum=setmetatable({},{__index=function(t,k) local v=setmetatable({},{__index=function(_,name) return name end});rawset(t,k,v);return v end})
local player={UserId=7,DisplayName='Defender',PlayerGui=node('PlayerGui')}
function player:WaitForChild(k) return self[k] end
local players={LocalPlayer=player,GetPlayerByUserId=function() return player end}
local shared={};function shared:WaitForChild(k) return self[k] end
local rs={Shared=shared};function rs:WaitForChild(k) return self[k] end
local gui={SelectedObject=nil}
local prompts={PromptShown=signal(),PromptHidden=signal(),Enabled=true}
local game={GetService=function(_,name) return ({Players=players,ReplicatedStorage=rs,GuiService=gui,ProximityPromptService=prompts})[name] end}
local portrait={add=function(parent,kind,pos,size) local p=node('ViewportFrame');p.Parent=parent;return p end}
portrait.crate=function(parent,pos,size) local p=node('ViewportFrame');p.Name='RecruitmentChest';p.Parent=parent;return p end
shared.PortraitController=portrait
local function udim2(xs,xo,ys,yo) local v={xs,xo,ys,yo};v.X={Scale=xs,Offset=xo};v.Y={Scale=ys,Offset=yo};return v end
local function offset(x,y) local v={x,y};v.X={Scale=0,Offset=x};v.Y={Scale=0,Offset=y};return v end
local function scale(x,y) local v={x,y};v.X={Scale=x,Offset=0};v.Y={Scale=y,Offset=0};return v end
shared.KenneyUI={forLabel=function() return 'Test' end,add=function(parent,key) local p=node('ImageLabel');p.Name='Kenney'..key;p.Parent=parent;return p end}
local env=setmetatable({game=game,Instance={new=node},Enum=enum,Color3=color3,UDim={new=tuple},UDim2={new=udim2,fromOffset=offset,fromScale=scale},Vector2={new=tuple,zero={}},script={Parent=shared}},{__index=getfenv()})
env.require=function(value) return value end
local function load(source) local fn=assert(loadstring(source));setfenv(fn,env);return fn() end
__DATA__
shared.UIStyle=load(__STYLE__);local Prompt=load(__PROMPT__);local Lobby=load(__LOBBY__);local UI=load(__UI__);local Mini=load(__MINI__)
local actions={};local c={player=player,defs=shared.TowerDefinitions,config=shared.Config,camera={gamepad=false},building={endPlace=function() end},repairHold=function() end}
function c.camera:setUIBlocked(on) self.uiBlocked=on end
c.action=function(kind,payload) table.insert(actions,{kind=kind,payload=payload}) end
local cb={action=c.action,mode=function() end,path=function() end,clearSelection=function() table.insert(actions,{kind="clearSelection"}) end,stats=function() return {'Damage','Range'} end,graphics=function() return 'Medium' end,sound=function() return false end}
c.ui=UI.new(player,c.defs,c.config,cb);c.lobby=Lobby.new(c);c.mini=Mini.new(c)
local profile={coins=300,charts=3,revision=0,loadout={},units={}}
for i,kind in ipairs({'Brawler','Sniper','Summoner','Banker','Engineer','Sniper','Sniper'}) do local id='u'..i;profile.units[i]={id=id,kind=kind,mutation=''};if i<=6 then profile.loadout[i]=id end end
local app={screen='Lobby',role='Lobby',matchID=0,inventoryOpen=true,collection=profile,arenaBusy=false,queued=false,saveStatus='Session only test fixture'}
c.lobby:sync(app,{})
assert(c.lobby.closeButton.Text=='CLOSE / B','Close label was not assigned')
assert(c.lobby.inventoryButton.Text=='INVENTORY')
assert(c.lobby.unitGrid.ClassName=='UIGridLayout' and c.lobby.unitGrid.FillDirectionMaxCells==4)
assert(c.lobby.canvas.Name=='HubCanvas' and c.lobby.canvas.Size.X.Offset==1440)
assert(c.lobby.unitGrid.CellSize.X.Offset==178 and #c.lobby.loadoutSummary==6)
assert(c.lobby.unitList.Position.X.Offset+c.lobby.unitList.Size.X.Offset<c.lobby.previewHost.Position.X.Offset)
c.lobby.navButtons.Mutation.Activated:Fire();assert(actions[#actions].kind=='hubTravel' and actions[#actions].payload.menu=='Mutation')
assert(c.lobby.unitPreview.ClassName=='ViewportFrame' and c.lobby.unitPreview.Name=='SelectedTowerPreview')
assert(c.lobby.unitInfo.Text==shared.TowerGuide.descriptions.Brawler)
for key,value in pairs(shared.TowerDefinitions.Brawler) do if type(value)=='number' then assert(c.lobby.statRows[key], 'Missing base stat '..key) end end
assert(not c.lobby.pageText and not c.lobby.mutationTab and not c.lobby.buyCrate:IsDescendantOf(c.lobby.inventory),'Combined/paged inventory survived')
c.lobby.inventoryButton.Activated:Fire();assert(actions[#actions].kind=='inventoryOpen')
c.lobby.equipButton.Activated:Fire();assert(c.lobby.equipPopup.Visible and not c.lobby.confirmEquip.Active)
c.lobby.slots[3].Activated:Fire();assert(c.lobby.confirmEquip.Active and c.lobby.pendingSlot==3)
c.lobby.confirmEquip.Activated:Fire();assert(actions[#actions].kind=='equip' and actions[#actions].payload.unitID=='u1' and actions[#actions].payload.slot==3 and not c.lobby.equipPopup.Visible)
c.lobby.favoriteButton.Activated:Fire();assert(actions[#actions].kind=='favorite' and actions[#actions].payload.active)
c.lobby.lockButton.Activated:Fire();assert(actions[#actions].kind=='lockUnit' and actions[#actions].payload.active)
app.inventoryOpen=false;app.menu='Mutation';c.lobby:sync(app,{})
assert(c.lobby.mutations.Visible and not c.lobby.inventory.Visible)
c.lobby.mutationButtons.Giant.Activated:Fire();assert(c.lobby.chosenMutation=='Giant')
c.lobby.applyMutation.Activated:Fire();assert(actions[#actions].kind=='mutate' and actions[#actions].payload.mutation=='Giant')
c.lobby.rerollMutation.Activated:Fire();assert(actions[#actions].kind=='rerollMutation')
c.lobby.buyChart.Activated:Fire();assert(actions[#actions].kind=='chart')
profile.units[1].mutation='Giant';table.insert(profile.units,{id='u8',kind='Brawler',mutation=''});table.insert(profile.units,{id='u9',kind='King',mutation=''});profile.revision+=1
app.menu='Inventory';c.lobby:sync(app,{})
assert(c.lobby.unitCards.u1~=c.lobby.unitCards.u8)
assert(c.lobby.unitCards.u1:FindFirstChild('MutationBadge').Text=='HP' and c.lobby.unitCards.u8:FindFirstChild('MutationBadge').Text=='--')
c.lobby.unitCards.u9.Activated:Fire();assert(c.lobby.unitInfo.Text:find('Core',1,true) and c.lobby.statRows.SummonHealth and c.lobby.statRows.Range)
for i=10,150 do table.insert(profile.units,{id='u'..i,kind='Brawler',mutation=''}) end;profile.revision+=1;c.lobby:sync(app,{})
assert(#c.lobby.filtered==150 and c.lobby.unitCards.u150 and not c.lobby.pageText)
local models=0;for _ in pairs(c.lobby.cardModels) do models+=1 end;assert(models<=24,'Unbounded inventory portraits')
c.lobby.kindFilter='King';c.lobby:refreshCollection(true);assert(#c.lobby.filtered==1 and c.lobby.unitCards.u9 and not c.lobby.unitCards.u1)
c.lobby.kindFilter='All';c.lobby:refreshCollection(true)
app.menu='Recruit';c.lobby:sync(app,{})
assert(c.lobby.recruitment.Visible and c.lobby.buyCrate.Active and c.lobby.buyCrate.Text=='OPEN RANDOM CRATE · 100 COINS')
c.lobby.buyCrate.Activated:Fire();assert(actions[#actions].kind=='crate')
c.lobby.recruitChart.Activated:Fire();assert(actions[#actions].kind=='chart')
c.lobby.recruitChoices.King.Activated:Fire();c.lobby.buyRecruit.Activated:Fire();assert(actions[#actions].kind=='recruit' and actions[#actions].payload.kind=='King')
profile.lastRecruit={unitID='u151',kind='Sniper',source='crate',revision=8};profile.revision+=1;c.lobby:sync(app,{})
assert(c.lobby.recruitKind=='Sniper' and c.lobby.receipt.Text:find('u151',1,true))
app.queued=true;c.lobby:sync(app,{});assert(not c.lobby.buyCrate.Active and not c.lobby.buyRecruit.Active)
assert(c.lobby.navButtons.Inventory.Active and not c.lobby.navButtons.Mutation.Active)
c.lobby.navButtons.Inventory.Activated:Fire();assert(actions[#actions].kind=='inventoryOpen')
app.menu='Mutation';c.lobby:sync(app,{});assert(not c.lobby.buyChart.Active and not c.lobby.applyMutation.Active)
app.queued=false;app.screen='Match';app.role='Defender';app.menu='Inventory';c.lobby:sync(app,{phase='Combat'})
assert(c.lobby.inventory.Visible and not c.ui.gui.Enabled and not c.lobby.equipButton.Active and not c.lobby.favoriteButton.Active)
assert(c.camera.uiBlocked)
app.menu=nil;app.inventoryOpen=false;c.lobby:sync(app,{phase='Combat'});assert(not c.lobby:isModal() and c.ui.gui.Enabled and c.lobby.inventoryButton.Visible and not c.camera.uiBlocked)
local promptUI=Prompt.new(c);c.building.mode=nil;c.matchRole='Defender';c.mini.active=nil
local prompt=node('ProximityPrompt');prompt.Style='Custom';prompt.Enabled=true;prompt.ActionText='Inspect';prompt.ObjectText='Sniper';prompt.Parent=player.PlayerGui
prompts.PromptShown:Fire(prompt,enum.ProximityPromptInputType.Keyboard);promptUI:update();assert(promptUI.frame.Visible and promptUI.text.Text:find('Sniper',1,true))
c.building.mode='Slot1';promptUI:update();assert(not promptUI.frame.Visible and not prompts.Enabled)
c.building.mode=nil;promptUI:update();assert(prompts.Enabled)
local cards={};for i=1,6 do local kind=profile.units[i].kind;cards[i]={id='u'..i,kind=kind,mutation=i==1 and 'Giant' or '',cost=c.defs[kind].Cost,stats=c.defs[kind]} end
local state={buildMode=false,portalSites={},supplies={},terrain={},portalInterval=5,phase='Preparation',money=2000,health=100,baseHealth=100,wave=0,waveCount=20,remaining=0,towers={},walls={},time=0,player={},freeWallsRemaining=25,loadout=cards,canSendNext=true,autoSkip=false,activeWaves={},completedWaves=0,
 entryChoices={{x=1,z=10},{x=1,z=30},{x=40,z=10},{x=40,z=30}},upcoming={},spawn={x=1,z=20},goal={x=35,z=20},boundary='North',enemyMarkers={},message='',enemyCount=0,summonCount=0,navRebuilds=0,navMS=0,tickMS=0,routeMode='Combat',peaceTime=0,combatTime=0,kills=0,leaks=0,decisions={}}
c.ui:update(state,nil)
assert(c.ui.start.Text=='START RUN' and c.ui.start.Active)
assert(c.ui.bottom.Name=='UnitCards' and #c.ui.purchase.Slot1:GetChildren()>0 and not c.ui.purchase.Wall)
assert(not c.ui.supplyTray.Visible and c.ui.currency.Text=='$2000')
c.ui.buildButton.Activated:Fire();assert(actions[#actions].kind=='buildMode' and actions[#actions].payload.active==true)
state.buildMode=true;c.ui:update(state,nil);assert(c.ui.supplyTray.Visible and c.ui.supplyButtons.Gate and c.ui.supplyButtons.Teleporter)
c.ui.portalIntervalButton.Activated:Fire();assert(actions[#actions].kind=='portalInterval' and actions[#actions].payload.value==10)
assert(c.ui.purchase.Slot1.Text:find('Giant',1,true) and c.ui.hotbarBadges[1].Text=='HP')
c.ui.entryButtons[2].Activated:Fire();assert(actions[#actions].kind=='entryChoice' and actions[#actions].payload.z==30)
c.ui.randomEntry.Activated:Fire();assert(actions[#actions].payload.random==true)
local tower={id=1,kind='Brawler',x=20,z=20,rotation=0,level=2,points=1,wall=false,targeting='First',perkChoices={},perks={},mutation='Giant',hp=100,stats=c.defs.Brawler,xp=3,nextXP=100,paidCost=200}
state.towers={tower};c.ui:renderSelection(state,{x=20,z=20});assert(c.ui.selected.Visible and c.ui.selected.Position[1]==1 and c.ui.status.Text:find('Giant',1,true))
local close=nil;for _,o in ipairs(c.ui.selected:GetChildren()) do if o.ClassName=='TextButton' and o.Text=='X' then close=o end end
assert(close);close.Activated:Fire();assert(actions[#actions].kind=='clearSelection')
state.towers={}

assert(c.ui.autoSkipButton.Text=='AUTO SKIP: OFF' and not c.ui.autoButton)
c.ui.autoSkipButton.Activated:Fire();assert(actions[#actions].kind=='autoSkip' and actions[#actions].payload.active==true)
state.phase='Combat';state.wave=2;state.remaining=5;state.activeWaves={{number=1},{number=2}};state.canSendNext=true;state.autoSkip=true;state.nextWaveIn=1.4
c.ui:update(state,nil)
assert(c.ui.autoSkipButton.Text=='AUTO SKIP: 2s')
assert(c.ui.start.Text=='SEND WAVE 3\n5 enemies remain' and c.ui.start.Active)
state.canSendNext=false;c.ui:update(state,nil);assert(not c.ui.start.Active)
state.phase='Victory';c.ui:update(state,nil);assert(c.ui.restartButton.Text=='RETURN TO LOBBY')
local buttons=0
for _,object in ipairs(all) do if object.ClassName=='TextButton' and not object.destroyed then
 buttons+=1;assert(object.Text~='Button','Default Button label survived menu construction')
end end
print('PASS: actual lobby/collection/combat/mini-game constructors and menu states; '..buttons..' live button labels; hub flows, portrait cards/currency, explicit Build Mode, five supplies, portal interval, mutation actions and custom prompts')
print('Boundary: GUI test doubles validate properties/actions, not Roblox rendering, layout, controller focus or engine transport.')
'''

def script(style):
    initializers = '\n'.join('shared.' + name + '=load(' + literal(source) + ')' for name, source in data.items())
    return (harness.replace('__DATA__', initializers)
            .replace('__LOBBY__', literal(sources['LobbyController']))
            .replace('__STYLE__', literal(style))
            .replace('__PROMPT__', literal(sources['PromptController']))
            .replace('__UI__', literal(sources['UIController']))
            .replace('__MINI__', literal(sources['MiniGameController'])))

with tempfile.TemporaryDirectory(prefix='pathforge-ui-') as directory:
    file = Path(directory) / 'labels.luau'
    file.write_text(script(sources['UIStyle']))
    result = subprocess.run([args.luau, str(file)], capture_output=True, text=True)
    print(result.stdout, end='')
    if result.returncode:
        raise SystemExit(result.stderr)
    # Prove the fixture reproduces the reported defect without editing any source.
    broken = sources['UIStyle'].replace('b.Text=value;', '', 1)
    assert broken != sources['UIStyle']
    file.write_text(script(broken))
    negative = subprocess.run([args.luau, str(file)], capture_output=True, text=True)
    assert negative.returncode != 0 and 'Close label was not assigned' in negative.stderr
    print('PASS: negative control catches the original missing-label assignment')
