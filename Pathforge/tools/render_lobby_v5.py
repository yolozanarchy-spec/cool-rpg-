"""Illustrate native LobbyWorld geometry with presentation labels, not engine UI."""
from pathlib import Path
import bpy
from mathutils import Vector
ROOT=Path(__file__).resolve().parents[1]
source=(ROOT/'tools/render_upgraded_models.py').read_text().split("box('Gallery ground'")[0]
exec(compile(source,str(ROOT/'tools/render_upgraded_models.py'),'exec'),globals())
scene.cycles.samples=40;scene.render.resolution_x=1600;scene.render.resolution_y=1100
def native(name,p,s,c,neon=False):return piece(dict(n=name,p=p,s=s,c=c,r=[0,0,0],shape='Block',m='Neon' if neon else 'SmoothPlastic'),(0,0,0))
native('Lobby island',(0,-1.5,0),(116,3,78),(.30,.475,.306))
native('Welcome avenue',(0,.06,15),(98,.12,10),(.592,.553,.447))
native('Siege base',(0,.25,-14),(26,.5,24),(.424,.424,.455))
for kind,x,z,sx,sz,col in [('Solo',-36,-14,22,22,(.275,.616,.459)),('Attacker',-6.4,-14,12,22,(.776,.290,.259)),('Defender',6.4,-14,12,22,(.259,.490,.824)),('Inventory',36,-14,22,22,(.576,.427,.765))]:
 native(kind+' platform',(x,.4,z),(sx,.8,sz),col)
 native(kind+' rune',(x,.83,z),(sx-2,.06,sz-2),tuple(v+(1-v)*.22 for v in col),True)
native('Collection chest',(36,2,-26),(6,3,4),(.467,.294,.169));native('Chest lid',(36,3.7,-26),(6.4,.5,4.4),(.922,.710,.314))
for x in (-53,53):
 for z in (-31,-10,18):
  native('Gate post',(x,3.5,z),(3,7,3),(.522,.584,.565))
  o=native('Lobby beacon',(x,7.8,z),(1.6,1.6,1.6),(.498,.882,.776),True);o.rotation_euler[1]=.785;o.rotation_euler[2]=.785
bpy.ops.object.camera_add(location=(1,-130,125));camera=bpy.context.object;camera.rotation_euler=(Vector((0,0,0))-camera.location).to_track_quat('-Z','Y').to_euler();camera.data.type='ORTHO';camera.data.ortho_scale=142;scene.camera=camera
white=material((.88,.95,.91),'Neon');gold=material((1,.81,.43),'Neon')
def text(value,pos,size,mat=white):
 t=bpy.data.curves.new('Caption','FONT');t.body=value;t.align_x='CENTER';t.size=size;o=bpy.data.objects.new(value,t);scene.collection.objects.link(o);o.location=pos;o.rotation_euler=camera.rotation_euler.copy();o.data.materials.append(mat)
text('P A T H F O R G E  /  THREE-PLATFORM LOBBY',(0,43,10),2.5,gold)
text('SOURCE-DERIVED RENDER / NOT A ROBLOX STUDIO SCREENSHOT',(0,38,7),1.15)
for value,x in [('01  SOLO WAVES',-36),('02  SIEGE DUEL',0),('03  COLLECTION',36)]:text(value,(x,-13,9),1.65,gold)
text('NORMAL CAMPAIGN',(-36,-30,1),1.1)
text('RED ATTACKS / BLUE DEFENDS',(0,-30,1),1.05)
text('FIRST ARRIVAL SETS THE RULES',(0,-35,1),.85)
text('SIX SLOTS / CRATES / CHARTS',(36,-30,1),.95)
text('Step onto a platform / one active battlefield per server',(0,11,3),1.45)
text('Presentation labels illustrate the implemented lobby geometry. Runtime interface is not pictured.',(0,-44,.4),.95)
for location,power,size in [((0,-20,100),64000,90),((-70,45,75),40000,75),((70,30,90),45000,75)]:
 bpy.ops.object.light_add(type='AREA',location=location);light=bpy.context.object;light.data.energy=power;light.data.size=size;light.rotation_euler=(Vector((0,0,0))-light.location).to_track_quat('-Z','Y').to_euler()
out=ROOT/'previews';scene.render.filepath=str(out/'lobby-v5-platforms.png');bpy.ops.wm.save_as_mainfile(filepath=str(out/'lobby-v5-platforms.blend'));bpy.ops.render.render(write_still=True)
