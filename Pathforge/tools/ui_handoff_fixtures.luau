-- Synthetic, clearly identified states for the source-based handoff captures.
local profile={coins=600,charts=4,revision=1,loadout={'u1','u2','u3','u4','u5','u12'},units={}}
for i,kind in ipairs({'Brawler','Sniper','Summoner','Banker','Engineer','Sniper','Sniper','Pyromancer','Cryomancer','Tesla','Artillery','King','Brawler','Engineer'}) do
 profile.units[i]={id='u'..i,kind=kind,mutation=i==1 and 'Berserker' or i==6 and 'Farsighted' or '',favorite=i==1,locked=false}
end
local app={screen='Lobby',role='Lobby',matchID=0,inventoryOpen=false,collection=profile,arenaBusy=false,queued=false,saveStatus='DEMO DATA / not a player save'}
local cards={};for i,id in ipairs(profile.loadout) do
 for _,u in ipairs(profile.units) do if u.id==id then cards[i]={id=id,kind=u.kind,mutation=u.mutation,cost=c.defs[u.kind].Cost,stats=c.defs[u.kind]} end end
end
local state={speed=1,buildMode=false,portalSites={},supplies={},terrain={},terrainKind='Trees',portalInterval=5,phase='Preparation',money=2000,health=100,baseHealth=100,wave=0,waveCount=20,remaining=0,towers={},walls={},time=0,realTime=0,player={position={x=30,z=22}},freeWallsRemaining=25,freeWallsTotal=25,loadout=cards,canSendNext=true,autoSkip=false,activeWaves={},completedWaves=0,
 entryChoices={{x=1,z=10},{x=1,z=30},{x=40,z=10},{x=40,z=30}},upcoming={{'Walker',12},{'Runner',4}},spawn={x=1,z=20},goal={x=35,z=20},boundary='North',enemyMarkers={},message='Example state for handoff / not a live match',enemyCount=0,summonCount=0,navRebuilds=0,navMS=0,tickMS=0,routeMode='Combat',peaceTime=0,combatTime=0,kills=0,leaks=0,decisions={}}
local result={}
local keep={'ClassName','Name','Scale','Position','Size','AnchorPoint','BackgroundColor3','BackgroundTransparency','BorderSizePixel','Text','Font','TextSize','TextColor3','TextTransparency','TextXAlignment','TextYAlignment','TextWrapped','TextStrokeTransparency','TextStrokeColor3','ZIndex','DisplayOrder','Active','Selectable','CanvasSize','CanvasPosition','ScrollBarThickness','ScrollBarImageColor3','ClipsDescendants','CellSize','CellPadding','FillDirectionMaxCells','LayoutOrder','CornerRadius','Color','Thickness','ApplyStrokeMode','PaddingLeft','PaddingRight','PaddingTop','PaddingBottom','SourceModel','IconKey','PlaceholderText','PlaceholderColor3'}
local function clean(v)
 if type(v)=='string' or type(v)=='number' or type(v)=='boolean' then return v end
 if type(v)~='table' then return nil end
 if v.components then return {rgb=v.components} end
 local out={};for i,x in ipairs(v) do out[i]=clean(x) end;return out
end
local function tree(node)
 if node.destroyed or node.Visible==false or (node.ClassName=='ScreenGui' and node.Enabled==false) then return nil end
 local out={};for _,key in ipairs(keep) do local v=clean(node[key]);if v~=nil then out[key]=v end end
 out.children={};for _,child in ipairs(node:GetChildren()) do local data=tree(child);if data then table.insert(out.children,data) end end;return out
end
local function snapshot(id,title,note,width,height)
 local roots={};for _,child in ipairs(player.PlayerGui:GetChildren()) do local data=tree(child);if data then table.insert(roots,data) end end
 table.insert(result,{id=id,title=title,note=note,width=width or 1440,height=height or 900,roots=roots})
end
local function hub(menu)
 app.screen='Lobby';app.role='Lobby';app.matchID=0;app.room=nil;app.queued=false;app.inventoryOpen=false;app.menu=menu;c.matchRole='Lobby'
 c.ui.gui.Enabled=false;c.mini:sync({minigames={}});c.lobby.equipPopup.Visible=false;c.lobby.catalogueOverlay.Visible=false
 c.lobby:sync(app,{});env.workspace.CurrentCamera.ViewportSize={X=1440,Y=900};c.lobby:update()
end
hub(nil);snapshot('01-lobby-overview','Lobby overview','UI overlay only. The 3D castle lobby is not captured here; see lobby-layout.svg.')
c.lobby.selected='u1';c.lobby.sort='Oldest';hub('Inventory');snapshot('02-loadout-hall','Loadout Hall','Synthetic 14-unit collection; actual card, ID, mutation and stat controls.')
c.lobby:openEquip();c.lobby.pendingSlot=4;c.lobby:refreshEquip();snapshot('03-equip-unit','Equip unit / six slots','Selected u1 already occupies slot 1; confirming slot 4 would swap those IDs.')
c.lobby.kindFilter='Brawler';c.lobby.selected='u13';hub('Inventory');snapshot('04-duplicate-units','Duplicate units','u1 is a mutated Brawler; u13 is a separate normal Brawler.')
c.lobby.kindFilter='King';c.lobby.selected='u12';hub('Inventory');snapshot('05-king-inspection','King inspection','Description and normal base stats. Additional stats and troop roster are inside the scroll area.')
c.lobby.kindFilter='All';c.lobby.talentUnitID='u2';c.lobby.chosenMutation='Farsighted';hub('Mutation');snapshot('06-mutation-shrine','Mutation Shrine','Eight current mutation definitions; one mutation per owned unit.')
profile.lastRecruit={unitID='u14',kind='Engineer',source='crate',revision=1};hub('Recruit');snapshot('07-recruitment','Recruitment Workshop','Demonstration receipt for u14. Equal tower odds remain 1/10; prices come from source.')
c.lobby.catalogueOverlay.Visible=true;snapshot('08-catalogue','Tower catalogue / first rows','Playable and planned designs are explicitly labeled.')
local roadmap=c.lobby.catalogueOverlay:FindFirstChild('TowerRoadmap');roadmap.CanvasPosition={0,480,X=0,Y=480};snapshot('09-catalogue-planned','Tower catalogue / later rows','Scroll continuation, including planned towers; these cannot drop from crates.')
hub('Info');snapshot('10-help','How to play','Current help text from the actual controller.')
hub('Battle');snapshot('11-battle-menu','Battle Portal menu','Solo and hosted siege instructions; physical pads still start/join modes.')
hub(nil);app.queued=true;app.room={host=7,attacker=7,ready={},status='Configuring',member=true,settings={budget='Standard',buildTime=60,duration=180}};c.lobby:sync(app,{});snapshot('12-siege-settings','Siege host settings','The first player sets settings before joining opens.')
app.room.status='Open';app.room.defender=8;app.room.ready[8]=true;c.lobby:sync(app,{});snapshot('13-siege-ready','Siege queue / readiness','One attacker and one defender. Both must mark Ready.')
local function field()
 app.screen='Match';app.role='Defender';app.matchID=1;app.menu=nil;app.queued=false;app.room=nil;c.matchRole='Defender';c.state=state
 c.mini:sync({minigames={}});c.lobby:sync(app,state);c.ui:toggleRadial(false);c.ui.planning.Visible=false;c.ui.help.Visible=false;c.ui.debug.Visible=false;c.ui.choicePanel.Visible=false;c.ui:renderSelection(state,nil);c.ui:setMode(nil,0);c.ui:update(state,nil)
 env.workspace.CurrentCamera.ViewportSize={X=1280,Y=760};c.lobby:update()
end
state.siege={energy=68,energyCap=120,prices={Walker=10,Runner=15,Tank=40,Berserker=30,Healer=35},remaining=174,buildRemaining=0};state.phase='Combat';state.health=90
field();app.role='Attacker';c.matchRole='Attacker';c.lobby:sync(app,state);snapshot('14-attacker','Red attacker commander','Energy-based enemy sends; no direct monster control.',1280,760)
state.siege=nil;state.phase='Preparation';state.health=100;field();snapshot('15-combat-preparation','Defender HUD / preparation','HUD only. World, avatar, live route beams and placement ghosts are not reproduced.',1280,760)
state.buildMode=true;field();c.ui.planning.Visible=true;c.ui:update(state,nil);snapshot('16-battlefield-plan','Build Mode / battlefield plan','Four entry choices, boundary, portal cadence and all-route toggle.',1280,760)
c.ui.planning.Visible=false;c.ui:update(state,nil);c.ui:setMode('Spikes',0);c.ui:toggleRadial(true);snapshot('17-build-radial','Build radial and supplies','Six equipped units plus five building supplies; actual prices and free-wall allowance.',1280,760)
state.phase='Combat';state.wave=6;state.remaining=23;state.time=128;state.realTime=50;state.speed=3;state.autoSkip=true;state.canSendNext=true;state.nextWaveIn=2;state.activeWaves={{number=5},{number=6}};state.enemyCount=23;state.portalSites={{x=24,z=7,state='Warning',opensAt=60}};state.enemyMarkers={{x=11,z=14},{x=12,z=15}};state.entryChoices={}
field();snapshot('18-combat-overlap','Combat / overlapping waves','Auto Skip, 3x speed and a forming portal warning. Live route geometry is outside this UI capture.',1280,760)
local tower={id=1,unitID='u2',kind='Sniper',x=20,z=20,rotation=0,level=1,points=0,wall=false,targeting='First',perkChoices={},perks={},mutation='',hp=c.defs.Sniper.Health,stats=table.clone(c.defs.Sniper),xp=35,nextXP=100,paidCost=c.defs.Sniper.Cost}
state.towers={tower};field();c.ui:update(state,{x=20,z=20});snapshot('19-tower-inspection','Placed-tower inspection','Real Sniper base values in a synthetic match state; stats scroll independently.',1280,760)
tower.level=10;tower.points=2;tower.perkChoices={'chain','harvest','longwatch'};field();c.ui:update(state,{x=20,z=20});c.ui:openMilestone(tower);snapshot('20-milestone','Milestone upgrade choices','Three real compatible Sniper offers. This is match progression, not an owned-unit level.',1280,760)
state.towers={};state.walls={{id=4,kind='Wall',x=20,z=20,hp=100,maxHP=100,free=true}};state.phase='Preparation';field();c.ui:update(state,{x=20,z=20});snapshot('21-wall-inspection','Wall inspection','Free-wall refund and support rules are displayed by current source.',1280,760)
state.walls={};state.supplies={{id=2,kind='Teleporter',x=20,z=20,paidCost=120,peer=830}};field();c.ui:update(state,{x=20,z=20});snapshot('22-supply-inspection','Teleporter inspection','Existing linked-supply information and Build Mode removal action.',1280,760)
state.supplies={};state.phase='Victory';state.kills=250;state.leaks=0;state.message='Demonstration result';field();snapshot('23-victory','Victory result','Example result only; this does not prove a completed live campaign.',1280,760)
state.phase='Defeat';state.health=0;state.leaks=12;field();snapshot('24-defeat','Defeat result','Example result panel and Return to Lobby action.',1280,760)
state.phase='Combat';state.health=85;state.buildMode=false;state.message='Example active combat';field()
for i,kind in ipairs({'Blacksmith','Mining','CoreCharging'}) do
 c.mini:sync({time=50,minigames={active={id='demo-'..kind,kind=kind,serverTime=50,round=2,rounds=kind=='Blacksmith' and 5 or 3,score=1,deadline=62,roundStart=49,strikeStarted=49,period=1.8,targetCenter=.55,zoneWidth=.3,target=3,targetUntil=52,sequence={1,3,2},displayUntil=kind=='CoreCharging' and 52 or 0,playbackInterval=.45,inputIndex=1}}});c.mini:update(0)
 snapshot(string.format('%02d-',24+i)..kind:lower(),kind..' station mini-game','Actual station UI with a synthetic server-owned session state.',1280,760)
end
c.mini.active.displayUntil=49;c.mini:update(0);snapshot('28-core-input','Core Charging / repeat sequence','Input phase after playback, using the same synthetic session.',1280,760)
field();c.ui.help.Visible=true;snapshot('29-field-help','Field controls','Keyboard controls. Gamepad labels switch through the same controller.',1280,760)
c.ui.help.Visible=false;c.ui.debug.Visible=true;c.ui:update(state,nil);snapshot('30-navigation-inspector','Navigation debug inspector','Developer data overlay; example numbers are fixture values.',1280,760)
c.ui.debug.Visible=false;local promptUI=Prompt.new(c);c.building.mode=nil;c.mini.active=nil
local prompt=node('ProximityPrompt');prompt.Style='Custom';prompt.Enabled=true;prompt.ActionText='Inspect';prompt.ObjectText='Sniper';prompt.Parent=player.PlayerGui
prompts.PromptShown:Fire(prompt,'Keyboard');promptUI:update();snapshot('31-interaction-prompt','Context interaction hint','Custom prompt placement and keyboard label; real engine range/input logic is not run.',1280,760)
local function json(v)
 if type(v)=='string' then return '"'..v:gsub('[%z\1-\31\\"]',function(c) if c=='"' then return '\\"' elseif c=='\\' then return '\\\\' elseif c=='\n' then return '\\n' elseif c=='\r' then return '\\r' elseif c=='\t' then return '\\t' else return string.format('\\u%04x',string.byte(c)) end end)..'"' end
 if type(v)=='number' then assert(v==v and v<math.huge and v>-math.huge);return tostring(v) end
 if type(v)=='boolean' then return tostring(v) end
 local rows={};if #v>0 then for _,x in ipairs(v) do table.insert(rows,json(x)) end;return '['..table.concat(rows,',')..']' end
 for k,x in pairs(v) do table.insert(rows,json(k)..':'..json(x)) end;return '{'..table.concat(rows,',')..'}'
end
print(json(result))
