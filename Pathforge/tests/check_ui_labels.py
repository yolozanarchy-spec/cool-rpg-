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
           for name in ('LobbyController', 'UIController', 'MiniGameController')}
data = {name: (ROOT / 'src/ReplicatedStorage/Shared' / (name + '.lua')).read_text()
        for name in ('CollectionDefinitions', 'MutationDefinitions', 'TowerDefinitions', 'MilestoneDefinitions', 'Config')}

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
 function s:Fire() for _,fn in ipairs(self.callbacks) do fn() end end
 return s
end
local function node(kind)
 local o=setmetatable({props={ClassName=kind,Name=kind,Visible=true,Enabled=true,children={},Activated=signal(),Text=kind=='TextButton' and 'Button' or ''}},Object)
 table.insert(all,o);return o
end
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
local game={GetService=function(_,name) return ({Players=players,ReplicatedStorage=rs,GuiService=gui})[name] end}
local portrait={add=function(parent,kind,pos,size) local p=node('ViewportFrame');p.Parent=parent;return p end}
local env=setmetatable({game=game,Instance={new=node},Enum=enum,Color3=color3,UDim={new=tuple},UDim2={new=tuple,fromOffset=tuple,fromScale=tuple},Vector2={new=tuple,zero={}},script={Parent={PortraitController=portrait}}},{__index=getfenv()})
env.require=function(value) return value end
local function load(source) local fn=assert(loadstring(source));setfenv(fn,env);return fn() end
__DATA__
local Lobby=load(__LOBBY__);local UI=load(__UI__);local Mini=load(__MINI__)
local actions={};local c={player=player,defs=shared.TowerDefinitions,config=shared.Config,camera={gamepad=false},building={endPlace=function() end},repairHold=function() end}
c.action=function(kind,payload) table.insert(actions,{kind=kind,payload=payload}) end
local cb={action=c.action,mode=function() end,path=function() end,stats=function() return {'Damage','Range'} end,graphics=function() return 'Medium' end,sound=function() return false end}
c.ui=UI.new(player,c.defs,c.config,cb);c.lobby=Lobby.new(c);c.mini=Mini.new(c)
local profile={coins=300,charts=3,revision=0,loadout={},units={}}
for i,kind in ipairs({'Brawler','Sniper','Summoner','Banker','Engineer','Sniper','Sniper'}) do local id='u'..i;profile.units[i]={id=id,kind=kind,mutation=''};if i<=6 then profile.loadout[i]=id end end
local app={screen='Lobby',role='Lobby',matchID=0,inventoryOpen=true,collection=profile,arenaBusy=false,queued=false,saveStatus='Session only test fixture'}
c.lobby:sync(app,{})
assert(c.lobby.closeButton.Text=='CLOSE / B','Close label was not assigned')
assert(c.lobby.buyCrate.Text=='OPEN CRATE · 100','Crate label was not assigned')
assert(c.lobby.buyRecruit.Text=='RECRUIT SELECTED · 100')
assert(c.lobby.buyChart.Text=='BUY TALENT CHART · 75')
for id,d in pairs(shared.MutationDefinitions) do assert(c.lobby.mutationButtons[id].Text:find(d.name,1,true),'Missing mutation label: '..id) end
assert(c.lobby.unitList:GetChildren()[1].Text:find('Brawler',1,true),'Owned unit label missing')
c.lobby.buyCrate.Activated:Fire();assert(actions[#actions].kind=='crate')
c.lobby.mutationButtons.Giant.Activated:Fire();assert(actions[#actions].kind=='mutate' and actions[#actions].payload.mutation=='Giant')
local cards={};for i=1,6 do local kind=profile.units[i].kind;cards[i]={id='u'..i,kind=kind,mutation='',cost=c.defs[kind].Cost,stats=c.defs[kind]} end
local state={phase='Preparation',money=2000,health=100,baseHealth=100,wave=0,waveCount=20,remaining=0,towers={},walls={},time=0,player={},freeWallsRemaining=25,loadout=cards,canSendNext=true,autoSkip=false,activeWaves={},completedWaves=0,
 upcoming={},spawn={x=1,z=20},goal={x=35,z=20},boundary='North',enemyMarkers={},message='',enemyCount=0,summonCount=0,navRebuilds=0,navMS=0,tickMS=0,routeMode='Combat',peaceTime=0,combatTime=0,kills=0,leaks=0,decisions={}}
c.ui:update(state,nil)
assert(c.ui.start.Text=='START RUN' and c.ui.start.Active)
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
print('PASS: actual lobby/collection/combat/mini-game constructors and menu states; '..buttons..' live button labels; crate/mutation/Auto Skip callbacks')
print('Boundary: GUI test doubles validate properties/actions, not Roblox rendering, layout, controller focus or engine transport.')
'''

def script(lobby):
    initializers = '\n'.join('shared.' + name + '=load(' + literal(source) + ')' for name, source in data.items())
    return (harness.replace('__DATA__', initializers)
            .replace('__LOBBY__', literal(lobby))
            .replace('__UI__', literal(sources['UIController']))
            .replace('__MINI__', literal(sources['MiniGameController'])))

with tempfile.TemporaryDirectory(prefix='pathforge-ui-') as directory:
    file = Path(directory) / 'labels.luau'
    file.write_text(script(sources['LobbyController']))
    result = subprocess.run([args.luau, str(file)], capture_output=True, text=True)
    print(result.stdout, end='')
    if result.returncode:
        raise SystemExit(result.stderr)
    # Prove the fixture reproduces the reported defect without editing any source.
    broken = sources['LobbyController'].replace('b.Text=value;', '', 1)
    assert broken != sources['LobbyController']
    file.write_text(script(broken))
    negative = subprocess.run([args.luau, str(file)], capture_output=True, text=True)
    assert negative.returncode != 0 and 'Close label was not assigned' in negative.stderr
    print('PASS: negative control catches the original missing-label assignment')
