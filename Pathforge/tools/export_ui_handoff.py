"""Export current client UI constructors/state using the existing GUI-double harness.
No gameplay source changes; captures are reconstructions, never Studio screenshots.
"""
from pathlib import Path
import ast,json,subprocess,argparse
ROOT=Path(__file__).resolve().parents[1]
p=argparse.ArgumentParser();p.add_argument('--luau',default='/tmp/pathforge-luau-tools/luau');a=p.parse_args()
OUT=ROOT/'handoff/v12-ui';OUT.mkdir(parents=True,exist_ok=True)
source=(ROOT/'tests/check_ui_labels.py').read_text();tree=ast.parse(source)
h=next(ast.literal_eval(n.value) for n in tree.body if isinstance(n,ast.Assign) and any(isinstance(t,ast.Name) and t.id=='harness' for t in n.targets))
h=h[:h.index('local profile=')]
h=h.replace("local color3={new=color,fromRGB=color}","local color3={new=function(r,g,b) return color(r*255,g*255,b*255) end,fromRGB=color}")
h=h.replace("local players={LocalPlayer=player,GetPlayerByUserId=function() return player end}","local players={LocalPlayer=player,GetPlayerByUserId=function(_,id) return {DisplayName=id==7 and 'Demo host' or 'Demo defender'} end}")
h=h.replace("local portrait={add=function(parent,kind,pos,size) local p=node('ViewportFrame');p.Parent=parent;return p end}","local portrait={add=function(parent,kind,pos,size) local p=node('ViewportFrame');p.Name='TowerPortrait';p.Position=pos;p.Size=size;p.BackgroundTransparency=1;p.SourceModel=kind;p.Parent=parent;return p end}")
h=h.replace("p.Name='RecruitmentChest';p.Parent=parent;return p end","p.Name='RecruitmentChest';p.Position=pos;p.Size=size;p.BackgroundTransparency=1;p.SourceModel='__Chest';p.Parent=parent;return p end")
h=h.replace("local function offset(x,y) local v={x,y};v.X={Scale=0,Offset=x};v.Y={Scale=0,Offset=y};return v end","local function offset(x,y) return udim2(0,x,0,y) end")
h=h.replace("local function scale(x,y) local v={x,y};v.X={Scale=x,Offset=0};v.Y={Scale=y,Offset=0};return v end","local function scale(x,y) return udim2(x,0,y,0) end")
h=h.replace("shared.KenneyUI={forLabel=function() return 'Test' end,add=function(parent,key) local p=node('ImageLabel');p.Name='Kenney'..key;p.Parent=parent;return p end}","""shared.KenneyUI={add=function(parent,key)
 local p=node('ImageLabel');p.Name='Kenney'..key;p.IconKey=key;p.BackgroundTransparency=1;p.Position=udim2(0,8,.5,-7);p.Size=offset(14,14);p.Parent=parent
 local pad=node('UIPadding');pad.PaddingLeft={0,24};pad.PaddingRight={0,4};pad.Parent=parent;return p end}
__ICON_SELECTOR__
shared.KenneyUI.forLabel=forLabel""")
icons=(ROOT/'src/StarterPlayer/StarterPlayerScripts/KenneyUI.lua').read_text();selector=icons[icons.index('function K.forLabel'):icons.index('\nreturn K')].replace('function K.forLabel','local function forLabel')
h=h.replace('__ICON_SELECTOR__',selector)
h=h.replace("Vector2={new=tuple,zero={}}","Vector2={new=function(x,y) return {x,y,X=x,Y=y} end,zero={0,0,X=0,Y=0}}")
h=h.replace("env.require=function(value) return value end","env.os={clock=function() return 42 end};env.workspace={CurrentCamera={ViewportSize={X=1440,Y=900}}};env.require=function(value) return value end")
h=h.replace("stats=function() return {'Damage','Range'} end","stats=function(kind) local names={};for k in pairs(c.defs[kind]) do if shared.StatDefinitions[k] then table.insert(names,k) end end;table.sort(names);return names end")
def literal(s):return '[========[\n'+s+'\n]========]'
fields=['CollectionDefinitions','MutationDefinitions','TowerDefinitions','MilestoneDefinitions','Config','RoyalUnitDefinitions','TowerGuide','InventoryQuery','BuildingDefinitions','StatDefinitions']
h=h.replace('__DATA__','\n'.join('shared.'+n+'=load('+literal((ROOT/'src/ReplicatedStorage/Shared'/(n+'.lua')).read_text())+')' for n in fields))
for token,n in [('STYLE','UIStyle'),('PROMPT','PromptController'),('LOBBY','LobbyController'),('UI','UIController'),('MINI','MiniGameController')]:h=h.replace('__'+token+'__',literal((ROOT/'src/StarterPlayer/StarterPlayerScripts'/(n+'.lua')).read_text()))
h+=(ROOT/'tools/ui_handoff_fixtures.luau').read_text()
file=OUT/'capture-fixtures.generated.luau';file.write_text(h)
r=subprocess.run([a.luau,str(file)],capture_output=True,text=True,cwd=ROOT)
assert r.returncode==0,r.stderr
snapshots=json.loads(r.stdout);file.unlink()
(OUT/'ui-snapshots.json').write_text(json.dumps(snapshots,separators=(',',':'))+'\n')
models=json.loads((ROOT/'assets/models.json').read_text())['models']
(OUT/'data.js').write_text('window.SNAPSHOTS='+json.dumps(snapshots,separators=(',',':'))+';\nwindow.MODELS='+json.dumps(models,separators=(',',':'))+';\n')
(OUT/'SOURCE-MANIFEST.json').write_text(json.dumps({'gameCommit':subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip(),'sourceOnly':True,'studioScreenshots':False,'fixtureData':True,'screens':[{'id':x['id'],'title':x['title'],'width':x['width'],'height':x['height'],'note':x['note']} for x in snapshots]},indent=2)+'\n')
print('PASS:',len(snapshots),'snapshots exported from actual current client constructors; no Studio screenshots claimed')
