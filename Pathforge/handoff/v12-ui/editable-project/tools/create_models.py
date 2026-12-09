"""Author native Roblox part models, then emit one catalogue for Studio, runtime and renders."""
from pathlib import Path
import json, math
ROOT=Path(__file__).resolve().parents[1]
MODELS={}
STONE=[.34,.39,.43]; DARK=[.10,.15,.19]; STEEL=[.47,.56,.60]; LIGHT=[.68,.76,.75]; GOLD=[.92,.66,.24]
ORANGE=[.92,.43,.19]; BLUE=[.23,.52,.83]; PURPLE=[.56,.31,.81]; MINT=[.15,.65,.50]
WHITE=[.84,.94,.92]
class Model:
 def __init__(self,name,role):self.name=name;self.parts=[];MODELS[name]={'role':role,'parts':self.parts}
 def part(self,n,p,s,c,r=None,shape='Block',m='SmoothPlastic'):
  self.parts.append(dict(n=n,p=[round(v,6) for v in p],s=[round(v,6) for v in s],c=c,r=[round(v,6) for v in (r or [0,0,0])],shape=shape,m=m))
 def box(self,n,p,s,c,r=None,m='SmoothPlastic'):self.part(n,p,s,c,r,m=m)
 def cyl(self,n,p,s,c,r=None,m='Metal'):self.part(n,p,s,c,r,shape='Cylinder',m=m)
 def ball(self,n,p,s,c,m='Neon'):self.part(n,p,s,c,shape='Ball',m=m)
 def gem(self,center,radius,halfheight,color):
  # Closed faceted diamond shell: each triangular face is two native WedgeParts.
  def sub(a,b):return [a[i]-b[i] for i in range(3)]
  def length(a):return math.sqrt(sum(v*v for v in a))
  def unit(a):l=length(a);return [v/l for v in a]
  def cross(a,b):return [a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]]
  ring=[(center[0]+radius,center[1],center[2]),(center[0],center[1],center[2]+radius),(center[0]-radius,center[1],center[2]),(center[0],center[1],center[2]-radius)]
  for tip in (-1,1):
   apex=(center[0],center[1]+tip*halfheight,center[2])
   for i in range(4):
    a,b=ring[i],ring[(i+1)%4];mid=[(a[j]+b[j])*.5 for j in range(3)]
    for end in (a,b):
     y=unit(sub(apex,mid));z=[-v for v in unit(sub(end,mid))];x=cross(y,z)
     R=[[x[j],y[j],z[j]] for j in range(3)]
     angleY=math.asin(max(-1,min(1,R[0][2])))
     angleX=math.atan2(-R[1][2],R[2][2]);angleZ=math.atan2(-R[0][1],R[0][0])
     h,d=length(sub(apex,mid)),length(sub(end,mid))
     position=[mid[j]+y[j]*h*.5-z[j]*d*.5 for j in range(3)]
     tint=[min(1,v*(.85+.05*i)) for v in color]
     self.part('Crystal facet',position,(.025,h,d),tint,[math.degrees(angleX),math.degrees(angleY),math.degrees(angleZ)],shape='Wedge',m='Neon')
 def base(self,color):
  self.cyl('Circular footing',(0,.20,0),(3.7,.40,3.7),DARK)
  self.box('Stone plinth',(0,.57,0),(3.15,.38,3.15),STONE)
  self.box('Color band',(0,.82,0),(2.88,.16,2.88),color)
  for x in (-1.37,1.37):
   for z in (-1.37,1.37):self.box('Corner block',(x,.96,z),(.4,.52,.4),STEEL)
 def eye(self,x,y,z,c=WHITE):self.box('Glowing lens',(x,y,z),(.24,.16,.08),c,m='Neon')
 def cross(self,p,color=WHITE,size=1):
  x,y,z=p;self.box('Repair cross vertical',(x,y,z),(.18*size,.68*size,.08),color,m='Neon');self.box('Repair cross horizontal',(x,y,z),(.60*size,.18*size,.09),color,m='Neon')
# Brawler: compact armored robot with oversized fists.
a=Model('Brawler','Orange armored close-combat bastion');a.base(ORANGE)
a.box('Torso',(0,1.75,0),(1.7,1.55,1.15),DARK)
a.box('Chest plate',(0,1.8,-.65),(1.45,1.05,.24),ORANGE)
a.box('Head',(0,3.02,-.05),(1.15,.83,1.03),ORANGE)
a.box('Visor',(0,3.02,-.59),(.94,.27,.10),DARK)
for x in (-.28,.28):a.eye(x,3.05,-.66)
for side in (-1,1):
 a.box('Shoulder',(side*1.02,2.46,0),(.68,.63,.86),STEEL)
 a.box('Forearm',(side*1.26,1.78,-.28),(.63,.73,.69),DARK,r=[0,0,side*12])
 a.box('Armored fist',(side*1.20,1.90,-.76),(1.05,.82,.90),ORANGE)
 for k in (-.24,0,.24):a.box('Steel knuckle',(side*1.2+k,2.05,-1.19),(.15,.34,.13),LIGHT)
 a.box('Helmet rivet',(side*.43,3.31,-.60),(.12,.12,.1),LIGHT)
a.box('Helmet crest',(0,3.52,0),(.36,.20,.70),STEEL)
# Sniper: braced watchtower, long barrel, scope and front insignia.
a=Model('Sniper','Blue elevated precision turret');a.base(BLUE)
for x in (-.83,.83):
 for z in (-.83,.83):a.box('Braced strut',(x,1.72,z),(.28,1.8,.28),STEEL,r=[z*10,0,-x*10])
a.box('Upper platform',(0,2.64,0),(2.70,.30,2.70),STONE)
for x in (-1.22,1.22):a.box('Guard rail',(x,3.02,0),(.16,.55,2.45),BLUE)
a.box('Banner',(0,2.12,-1.29),(.85,.92,.1),BLUE)
a.cross((0,2.16,-1.37),WHITE,.55)
a.cyl('Turret bearing',(0,2.95,0),(1.35,.40,1.35),DARK)
a.box('Receiver',(0,3.27,-.30),(.95,.62,1.15),BLUE)
a.cyl('Long rifle barrel',(0,3.29,-1.43),(.22,1.75,.22),STEEL,[90,0,0])
a.cyl('Muzzle ring',(0,3.29,-2.27),(.38,.26,.38),DARK,[90,0,0])
a.cyl('Scope',(0,3.75,-.24),(.30,.85,.30),DARK,[90,0,0])
a.ball('Scope lens',(0,3.75,-.67),(.24,.24,.08),[.18,.83,1])
# Summoner: luminous floating crystal, ring, four runic pillars.
a=Model('Summoner','Violet rune shrine with floating crystal');a.base(PURPLE)
a.cyl('Ritual pedestal',(0,1.34,0),(2.18,.85,2.18),STONE)
a.cyl('Runic ring',(0,1.82,0),(2.50,.18,2.50),PURPLE,m='Neon')
a.gem((0,3.10,0),.93,1.25,[.66,.40,.96])
for x in (-1.06,1.06):
 for z in (-1.06,1.06):
  a.box('Rune pillar',(x,1.58,z),(.44,1.44,.44),STONE)
  a.box('Rune cap',(x,2.31,z),(.59,.18,.59),STEEL)
  a.box('Rune light',(x,1.75,z-.24),(.12,.52,.06),PURPLE,m='Neon')
for i in range(4):
 t=i*math.pi/2;a.box('Orbiting shard',(math.cos(t)*1.3,2.8+math.sin(t)*.2,math.sin(t)*1.3),(.26,.55,.26),PURPLE,r=[25,i*45,25],m='Neon')
# Banker: readable vault, coin stacks, gold cog and illuminated lock.
a=Model('Banker','Gold secure vault and passive income machine');a.base(GOLD)
a.box('Vault block',(0,2.02,0),(2.55,2.25,2.20),STONE)
a.box('Vault face',(0,2.0,-1.19),(2.10,1.91,.18),GOLD)
a.box('Vault door',(0,2.0,-1.31),(1.69,1.53,.15),DARK)
a.cyl('Circular lock',(0,2.04,-1.46),(1.20,.18,1.20),GOLD,[90,0,0])
a.cross((0,2.04,-1.59),LIGHT,.8)
for x in (-.91,.91):
 for y in (1.25,2.73):a.ball('Vault rivet',(x,y,-1.37),(.17,.17,.10),LIGHT,m='Metal')
a.box('Roof trim',(0,3.22,0),(2.9,.24,2.52),GOLD)
for x,z,count in [(-.65,0,3),(.10,.35,4),(.75,-.35,2)]:
 for i in range(count):a.cyl('Stacked gold coin',(x,3.43+i*.13,z),(.65,.11,.65),GOLD)
for i in range(8):
 t=i*math.pi/4;a.box('Side gear tooth',(1.38,2.18+math.cos(t)*.61,math.sin(t)*.61),(.22,.28,.28),GOLD,r=[i*45,0,0])
a.cyl('Side gear hub',(1.36,2.18,0),(1.02,.18,1.02),GOLD,[0,0,90])
# Engineer: braced workshop, tool rail, articulated mechanical wrench.
a=Model('Engineer','Teal repair workshop with articulated wrench');a.base(MINT)
a.box('Workshop',(0,1.85,0),(2.3,1.8,1.95),STONE)
a.box('Roof',(0,2.86,0),(2.85,.28,2.55),MINT)
a.box('Front board',(0,1.95,-1.04),(1.12,1.11,.14),DARK);a.cross((0,2,-1.15),WHITE,1.05)
for x in (-.93,.93):a.box('Front support',(x,1.84,-1.12),(.18,1.79,.18),GOLD)
a.box('Tool rail',(0,1.1,-1.11),(1.8,.13,.14),STEEL)
for x in (-.65,.65):
 a.box('Hanging wrench handle',(x,1.44,-1.20),(.10,.61,.10),LIGHT)
 a.box('Wrench jaw',(x,1.78,-1.20),(.27,.15,.1),LIGHT)
a.cyl('Arm bearing',(.70,3.08,.4),(.69,.32,.69),STEEL)
a.box('Lower hydraulic arm',(.65,3.55,.30),(.28,1.0,.28),GOLD,r=[0,0,30])
a.box('Upper hydraulic arm',(.25,4.17,.30),(.33,1.0,.3),STEEL,r=[0,0,-40])
a.cyl('Elbow pin',(.40,3.95,.30),(.40,.4,.40),GOLD,[90,0,0])
a.box('Wrench stem',(-.15,4.55,.30),(.24,.65,.20),LIGHT,r=[0,0,-30])
for x,r in [(-.46,-28),(.03,28)]:a.box('Wrench jaw',(x,4.88,.30),(.17,.53,.24),LIGHT,r=[0,0,r])
# Enemies: compact, recognizable silhouettes. Static block rigs (no Humanoid overhead).
def person(name,color,body=(.95,1.05,.65),leg=.8):
 a=Model(name,name+' enemy')
 for side in (-1,1):
  a.box('Boot',(side*.28,.20,-.10),(.43,.36,.76),DARK)
  a.box('Leg',(side*.28,.75,0),(.37,leg,.43),color)
 a.box('Torso',(0,1.46,0),body,color)
 a.box('Belt',(0,1.03,0),(1.02,.17,.70),DARK)
 a.box('Head',(0,2.36,-.06),(.76,.72,.72),color)
 for x in (-.19,.19):a.eye(x,2.40,-.445)
 for side in (-1,1):a.box('Arm',(side*.72,1.43,-.05),(.34,.90,.41),color,r=[0,0,side*12])
 return a

a=person('Walker',[.40,.59,.27]);a.box('Moss shoulder',(-.64,1.99,0),(.65,.32,.76),[.31,.44,.16]);a.box('Moss crest',(-.13,2.78,0),(.38,.17,.6),[.28,.41,.13])
a=person('Runner',[.96,.68,.21],(.70,.91,.52));a.box('Scout visor',(0,2.44,-.47),(.8,.29,.1),DARK)
a.box('Scarf tail',(.66,1.97,.18),(.95,.15,.34),GOLD,r=[0,15,-20]);a.box('Helmet ridge',(0,2.78,.08),(.20,.16,.68),LIGHT)
a=person('Tank',[.40,.50,.64],(1.50,1.35,.95))
a.box('Chest armor',(0,1.59,-.54),(1.45,1.10,.18),STEEL);a.box('Great helm',(0,2.48,-.05),(1.08,.95,.93),STONE)
a.box('Helmet visor',(0,2.43,-.55),(.80,.15,.1),[.35,.85,.92],m='Neon')
for side in (-1,1):a.box('Heavy pauldron',(side*.89,2.02,0),(.75,.58,1.0),STEEL)
a=person('Berserker',[.74,.25,.17]);a.box('War helm',(0,2.53,.02),(.94,.82,.88),ORANGE)
a.box('Eyeslit',(0,2.43,-.47),(.65,.14,.1),WHITE,m='Neon')
for side in (-1,1):
 a.box('Helm horn',(side*.46,3.02,.01),(.20,.58,.22),GOLD,r=[0,0,-side*24])
 a.box('Axe handle',(side*1.01,1.24,-.32),(.13,1.46,.14),DARK,r=[0,0,-side*14])
 a.box('Axe blade',(side*1.12,1.90,-.32),(.64,.54,.18),LIGHT,r=[0,0,-side*14])
a=person('Healer',MINT);a.box('Robe skirt',(0,.73,0),(1.13,1.23,.84),[.13,.43,.35])
a.box('Hood',(0,2.56,.04),(.98,.91,.91),MINT);a.box('Hood shadow',(0,2.39,-.45),(.67,.52,.08),DARK)
for x in (-.18,.18):a.eye(x,2.44,-.51)
a.box('Healing staff',(.99,1.55,-.11),(.14,3.05,.14),GOLD)
a.box('Staff crystal',(.99,3.27,-.11),(.48,.63,.48),[.40,1,.80],r=[0,40,30],m='Neon')
a=person('Sentinel',PURPLE);a.box('Sentinel breastplate',(0,1.54,-.38),(.79,.80,.16),STEEL);a.box('Sentinel rune',(0,1.58,-.49),(.22,.40,.08),PURPLE,m='Neon')
# Wall and core.
a=Model('Wall','Stone crenellated support wall')
a.box('Wall foundation',(0,.25,0),(3.85,.50,3.85),STONE)
a.box('Wall main',(0,2.5,0),(3.55,4.0,3.55),[.40,.47,.48])
for y in (1.4,2.8,4.2):a.box('Stone course',(0,y,0),(3.69,.12,3.69),STEEL)
a.box('Tower mounting surface',(0,4.88,0),(3.85,.24,3.85),STONE)
for x in (-1.43,1.43):
 for z in (-1.43,1.43):a.box('Merlon',(x,4.64,z),(.57,.71,.57),LIGHT)
a=Model('Core','Teal crystalline bastion core')
a.cyl('Core base',(0,.24,0),(3.85,.48,3.85),DARK)
a.cyl('Core dais',(0,.64,0),(3.3,.39,3.3),STONE)
a.cyl('Core seal',(0,.89,0),(2.9,.13,2.9),MINT,m='Neon')
a.gem((0,3.3,0),1.05,2.10,[.26,.95,.79])
for i in range(4):
 t=i*math.pi/2;x,z=math.cos(t)*1.30,math.sin(t)*1.3
 a.box('Core buttress',(x,1.45,z),(.44,1.35,.44),STEEL)
 a.box('Core node',(x,2.18,z),(.37,.22,.37),MINT,m='Neon')
a=Model('SpawnPad','Enemy entry rune')
a.cyl('Spawn ring',(0,.10,0),(3.70,.20,3.7),DARK)
a.cyl('Spawn light',(0,.23,0),(3.1,.08,3.1),ORANGE,m='Neon')
a.cyl('Dark center',(0,.28,0),(2.6,.06,2.6),DARK)
for x in (-.6,.6):a.box('Entry rune',(x,.33,0),(.14,.08,1.5),ORANGE,m='Neon')

# Version 4 medieval trim: shared footprints, richer silhouettes, no stat changes.
for name in ('Brawler','Sniper','Summoner','Banker','Engineer'):
 a=Model.__new__(Model);a.name=name;a.parts=MODELS[name]['parts']
 for x in (-1.05,0,1.05):a.box('Foundation stone',(x,.52,-1.58),(.80,.25,.14),LIGHT)
 if name=='Sniper':
  for x,angle in ((-.62,18),(.62,-18)):a.box('Watchtower canopy',(x,4.24,.1),(1.45,.17,2.60),BLUE,r=[0,0,angle])
  a.box('Canopy ridge',(0,4.50,.1),(.22,.20,2.70),GOLD)
 if name=='Brawler':
  a.box('Chest sigil',(0,1.80,-.81),(.38,.48,.09),GOLD,r=[0,0,45])
 if name=='Summoner':
  for x in (-.65,.65):a.box('Rune pennant',(x,1.37,-1.32),(.35,.62,.08),PURPLE)
 if name=='Engineer':
  for x in (-.72,.72):a.box('Workshop roof slope',(x,3.04,0),(1.55,.17,2.65),MINT,r=[0,0,-x*18])
 if name=='Banker':
  a.box('Treasury crest',(0,2.85,-1.34),(.50,.30,.12),GOLD,r=[0,0,45])
a=Model.__new__(Model);a.parts=MODELS['SpawnPad']['parts']
for x in (-1.50,1.50):
 a.box('Portal arch pillar',(x,2.4,0),(.45,4.2,.65),STONE)
 a.box('Portal golden cap',(x,4.55,0),(.67,.25,.85),GOLD)
a.box('Portal lintel',(0,4.8,0),(3.7,.45,.8),STONE)
a.cyl('Portal glow',(0,2.55,0),(2.65,.12,2.65),[.97,.47,.19],[90,0,0],m='Neon')
a=Model.__new__(Model);a.parts=MODELS['Core']['parts']
for i in range(4):
 t=i*math.pi/2;a.box('Shrine gold cap',(math.cos(t)*1.3,2.39,math.sin(t)*1.3),(.48,.16,.48),GOLD)
# Replaceable village prefabs, placed on utility deck, never navigation obstructions.
for kind,color in [('BlacksmithStation',ORANGE),('MiningStation',BLUE),('ChargingStation',MINT)]:
 a=Model(kind,'Interactive medieval utility building')
 a.box('Village pad',(0,.18,0),(9,.36,8),STONE)
 for x in (-3.4,3.4):
  a.box('Timber post',(x,2.4,.7),(.35,4.4,.35),[.28,.18,.12])
  a.box('Roof slope',(x*.5,4.6,.3),(3.8,.22,5.6),color,r=[0,0,-x*8])
 a.box('Roof ridge',(0,5.52,.3),(.35,.24,5.8),GOLD)
 a.box('Back wall',(0,2,2.3),(6.8,3.7,.45),STONE)
 a.box('Service counter',(0,1.1,-1.6),(6.0,.40,1.1),[.42,.28,.16])
 for x in (-2.4,0,2.4):a.box('Stone foundation',(x,.62,-2.5),(2.15,.50,.65),LIGHT)
 if kind=='BlacksmithStation':
  a.box('Forge furnace',(-1,1.7,.4),(2.8,2.2,2.2),DARK)
  a.box('Forge embers',(-1,1.2,-.76),(1.8,.8,.12),ORANGE,m='Neon')
  a.box('Anvil',(1.8,1.5,-.4),(2.2,.6,.85),STEEL)
  a.box('Chimney',(-1,4.2,1),(1.2,4.4,1.2),STONE)
 elif kind=='MiningStation':
  for i in (-1,0,1):a.ball('Ore deposit',(i*1.8,1.8,-.5),(1.3,1.5,1.3),BLUE,m='Metal')
  a.box('Pickaxe handle',(2.5,2.4,1),(.16,2.3,.16),[.42,.28,.16],r=[0,0,25])
  a.box('Pickaxe head',(2.1,3.3,1),(1.3,.2,.3),STEEL,r=[0,0,25])
 else:
  a.cyl('Energy altar',(0,1.6,0),(2.5,.4,2.5),DARK)
  a.gem((0,2.75,0),.70,.9,MINT)
  for x in (-1.6,1.6):a.box('Channel rune',(x,1.55,-.5),(.22,.70,.12),MINT,m='Neon')

# Batch 1 collection towers: shared four-stud footprint, distinct original silhouettes.
a=Model('Pyromancer','Flame brazier with splash and lingering burns');a.base(ORANGE)
a.cyl('Brazier pedestal',(0,1.55,0),(1.6,1.35,1.6),STONE)
a.cyl('Bronze fire bowl',(0,2.35,0),(2.5,.45,2.5),GOLD)
for i in range(6):
 t=i*math.pi/3;a.box('Brazier tine',(math.cos(t)*1.05,2.75,math.sin(t)*1.05),(.22,1,.22),STEEL,r=[0,i*60,15])
a.gem((0,3.15,0),.65,1.1,[1,.47,.11])
for x in (-.75,.75):a.box('Cinder banner',(x,1.6,-1.15),(.38,.9,.1),ORANGE)
for i in range(3):a.ball('Forge embers',((i-1)*.4,3.7+i*.2,0),(.2,.2,.2),GOLD)
a=Model('Cryomancer','Glacial spire with frost rings');a.base([.31,.78,.96])
a.cyl('Ice altar',(0,1.45,0),(2.1,1.1,2.1),LIGHT)
a.gem((0,3.0,0),.85,1.5,[.37,.87,1])
for i in range(4):
 t=i*math.pi/2;a.box('Frost pylon',(math.cos(t)*1.2,2,math.sin(t)*1.2),(.28,2,.28),STEEL)
 a.box('Orbiting shard',(math.cos(t)*1.1,3.1,math.sin(t)*1.1),(.32,.55,.32),[.57,.93,1],r=[0,i*45,30],m='Neon')
for y in (1.9,2.2):a.cyl('Frost ring',(0,y,0),(2.35,.10,2.35),BLUE,m='Neon')
a=Model('Tesla','Copper lightning coil and violet conductors');a.base(PURPLE)
a.cyl('Coil mast',(0,2.3,0),(.65,3,.65),DARK)
for y in (1.3,1.7,2.1,2.5,2.9):a.cyl('Copper coil',(0,y,0),(1.6,.18,1.6),GOLD)
a.ball('Voltage orb',(0,3.75,0),(1.15,1.15,1.15),[.65,.62,1])
for side in (-1,1):
 a.box('Conductor arm',(side*.9,3.15,0),(1.5,.20,.23),STEEL,r=[0,0,side*20])
 a.ball('Voltage orb',(side*1.45,3.5,0),(.4,.4,.4),PURPLE)
 a.box('Power cabinet',(side*1.05,1.45,.5),(.6,.8,.7),STEEL)
a=Model('Artillery','Reinforced mortar with a deliberate dead zone');a.base([.47,.55,.32])
for side in (-1,1):
 a.box('Mortar cheek',(side*.94,1.65,0),(.40,1.5,2.2),STEEL)
 a.cyl('Elevation wheel',(side*1.2,1.75,0),(.75,.20,.75),GOLD,r=[0,0,90])
a.cyl('Mortar bearing',(0,1.3,0),(1.7,.35,1.7),DARK)
a.cyl('Long rifle barrel',(0,2.6,-.45),(1.0,2.5,1.0),[.37,.44,.27],r=[48,0,0])
a.cyl('Muzzle ring',(0,3.52,-1.28),(1.15,.24,1.15),STEEL,r=[48,0,0])
a.cyl('Bore shadow',(0,3.61,-1.37),(.82,.10,.82),DARK,r=[48,0,0])
for x in (-.65,0,.65):a.ball('Reserve shell',(x,1.3,1.1),(.42,.64,.42),GOLD,m='Metal')
for x in (-1,1):a.box('Front brace',(x,1,-1.15),(.25,.45,.75),LIGHT)

# Royal commander and three original allied silhouettes. The tower keeps a 4-stud base.
ROYAL=[.25,.43,.78]
a=Model('King','Royal commander whose troops deploy from the Bastion Core');a.base(ROYAL)
a.box('Throne seat',(0,1.15,.25),(2.2,.4,1.6),GOLD)
a.box('Throne back',(0,2.15,1),(2.1,2.4,.3),ROYAL)
for side in (-1,1):
 a.box('Throne post',(side*1.12,2,.8),(.25,2.6,.3),STEEL)
 a.box('Throne finial',(side*1.12,3.4,.8),(.4,.25,.4),GOLD)
 a.box('Royal boot',(side*.35,1.2,-.7),(.48,.5,.8),DARK)
 a.box('Arm',(side*.76,2.03,0),(.34,.9,.45),WHITE,r=[0,0,-side*12])
 a.box('Royal banner',(side*1.2,2.45,1.2),(.5,1.5,.1),ROYAL)
a.box('Royal robe',(0,1.95,0),(1.2,1.45,.8),WHITE)
a.box('Royal breastplate',(0,2,-.45),(1.1,1.15,.1),ROYAL)
a.box('Head',(0,2.95,-.05),(.85,.8,.8),[.80,.67,.48])
for x in (-.2,.2):a.eye(x,2.99,-.49,DARK)
a.box('Crown band',(0,3.45,-.04),(1.04,.25,.94),GOLD)
for x in (-.42,-.21,0,.21,.42):a.box('Crown point',(x,3.7,-.45),(.15,.44,.15),GOLD)
a.box('Command staff',(1.4,2.2,0),(.14,3.2,.14),GOLD)
a.gem((1.4,3.8,0),.28,.4,[.36,.72,1])

a=person('RoyalSwordsman',ROYAL);MODELS['RoyalSwordsman']['role']='Allied Royal swordsman'
a.box('Royal chestplate',(0,1.55,-.4),(.84,.9,.17),LIGHT)
a.box('Sword grip',(1.0,1.3,-.25),(.15,.6,.16),DARK)
a.box('Sword guard',(1.0,1.65,-.25),(.65,.12,.20),GOLD)
a.box('Sword blade',(1.0,2.30,-.25),(.22,1.25,.12),LIGHT)
a.box('Royal helm',(0,2.7,.02),(.98,.28,.95),STEEL)
a.cross((0,1.6,-.51),GOLD,.65)

a=person('RoyalArcher',[.27,.58,.66],(.82,1,.60));MODELS['RoyalArcher']['role']='Allied ranged Royal archer'
a.box('Archer hood',(0,2.6,.08),(.95,.82,.91),ROYAL)
a.box('Bow grip',(1.0,1.7,-.4),(.14,.6,.14),[.46,.28,.12])
for y,angle in ((1.18,22),(2.22,-22)):a.box('Bow limb',(1.05,y,-.4),(.12,.85,.13),GOLD,r=[0,0,angle])
a.box('Bow string',(1.22,1.7,-.4),(.035,1.7,.035),WHITE)
a.cyl('Arrow quiver',(-.32,1.9,.48),(.48,1,.48),[.42,.29,.16])
for x in (-.46,-.32,-.18):a.box('Quiver arrow',(x,2.5,.48),(.06,.8,.06),LIGHT)

a=person('RoyalGuard',ROYAL,(1.35,1.25,.8));MODELS['RoyalGuard']['role']='Allied armoured Royal guard'
a.box('Guard plate',(0,1.62,-.48),(1.3,1.1,.22),LIGHT)
a.box('Guard helm',(0,2.58,0),(1.12,.9,1),STEEL)
a.box('Guard eyeslit',(0,2.45,-.54),(.82,.16,.09),[.52,.85,1],m='Neon')
a.box('Gold shield',(-.87,1.5,-.67),(1.05,1.55,.24),GOLD)
a.box('Shield face',(-.87,1.5,-.82),(.83,1.3,.10),ROYAL)
a.cross((-.87,1.5,-.89),WHITE,.75)
for side in (-1,1):a.box('Guard pauldron',(side*.78,2.03,0),(.58,.42,.85),LIGHT)

# Version 8: readable specialist characters; same four-stud simulation footprint.
SKIN=[.72,.52,.36]
def specialist(kind,color,role):
 a=person(kind,color,(1.22,1.28,.72),.9);MODELS[kind]['role']=role
 a.box('Skin face',(0,2.36,-.1),(.78,.72,.77),SKIN)
 a.box('Hair',(0,2.76,-.02),(.83,.16,.78),[.18,.14,.12])
 for x in (-.18,.18):a.box('Eye',(x,2.40,-.50),(.10,.10,.05),DARK)
 a.box('Tunic seam',(0,1.5,-.39),(.12,1.1,.08),LIGHT)
 return a

a=specialist('Brawler',ORANGE,'Armoured frontline fighter with oversized gauntlets')
a.box('Chest plate',(0,1.58,-.46),(1.18,.85,.17),STEEL)
a.box('Chest sigil',(0,1.75,-.57),(.32,.38,.09),GOLD)
for side in (-1,1):
 a.box('Shoulder armour',(side*.74,1.98,0),(.56,.38,.8),STEEL)
 a.box('Armored fist',(side*.93,1.20,-.38),(.78,.72,.82),ORANGE)
 for k in (-.19,0,.19):a.box('Steel knuckle',(side*.93+k,1.26,-.82),(.12,.22,.10),LIGHT)
a.box('Headband',(0,2.60,-.14),(.87,.16,.81),ORANGE)

a=specialist('Sniper',BLUE,'Hooded marksman carrying a long scoped rifle')
a.box('Hood',(0,2.59,.10),(1.04,.97,.85),BLUE)
a.box('Face',(0,2.38,-.38),(.70,.64,.24),SKIN)
for x in (-.16,.16):a.box('Eye',(x,2.40,-.515),(.09,.10,.04),DARK)
a.box('Cloak',(0,1.54,.44),(1.3,1.6,.18),[.19,.29,.39])
a.box('Rifle receiver',(.50,1.63,-.70),(.34,.38,1.25),DARK)
a.box('Rifle stock',(.50,1.48,.09),(.33,.6,.56),[.35,.25,.16])
a.cyl('Long rifle barrel',(.50,1.68,-1.57),(.14,1.2,.14),STEEL,[90,0,0])
a.cyl('Muzzle ring',(.50,1.68,-2.20),(.23,.16,.23),DARK,[90,0,0])
a.cyl('Rifle scope',(.50,1.99,-.62),(.25,.65,.25),DARK,[90,0,0])
a.box('Scope glass',(.50,1.99,-.97),(.18,.18,.06),[.43,.68,.83])

a=specialist('Engineer',MINT,'Repair specialist carrying a wrench and tool backpack')
a.box('Work apron',(0,1.43,-.44),(1.10,1.11,.12),[.40,.29,.19])
a.box('Hard hat',(0,2.82,-.06),(1.03,.22,.98),[.85,.65,.24])
a.box('Hat brim',(0,2.73,-.15),(1.14,.12,1.12),[.85,.65,.24])
a.box('Tool pack',(0,1.75,.60),(1.05,1.2,.45),DARK)
for x in (-.35,.35):a.box('Tool strap',(x,1.7,.85),(.12,1,.08),STEEL)
a.box('Wrench stem',(.95,1.54,-.43),(.16,1.20,.19),LIGHT,r=[0,0,-12])
for x,angle in ((.79,-22),(1.12,22)):a.box('Wrench jaw',(x,2.12,-.43),(.15,.43,.2),LIGHT,r=[0,0,angle])
a.cross((0,1.48,-.53),WHITE,.65)

a=specialist('Pyromancer',[.66,.25,.15],'Robe-clad fire mage with a staff')
a.box('Robe',(0,1.02,0),(1.3,1.1,.86),[.54,.19,.12])
a.box('Mantle',(0,1.99,.02),(1.6,.34,.92),ORANGE)
a.box('Hood',(0,2.56,.07),(.99,1.0,.88),[.54,.19,.12])
a.box('Face',(0,2.36,-.39),(.7,.64,.24),SKIN)
for x in (-.17,.17):a.box('Eye',(x,2.40,-.52),(.09,.1,.04),DARK)
a.box('Staff',(1.03,1.68,-.20),(.13,2.9,.13),[.31,.23,.17])
a.box('Staff collar',(1.03,2.83,-.20),(.38,.22,.38),GOLD)
a.ball('Staff ember',(1.03,3.23,-.20),(.55,.82,.55),[.98,.46,.15])

def lua(value):
 if isinstance(value,dict):return '{'+','.join('['+json.dumps(k)+']='+lua(v) for k,v in value.items())+'}'
 if isinstance(value,(list,tuple)):return '{'+','.join(lua(v) for v in value)+'}'
 if isinstance(value,str):return json.dumps(value,ensure_ascii=True)
 return str(round(value,6))

def write():
 (ROOT/'assets').mkdir(exist_ok=True)
 (ROOT/'assets/models.json').write_text(json.dumps({'version':8,'models':MODELS},indent=2)+'\n')
 (ROOT/'src/ReplicatedStorage/Shared/ModelDefinitions.lua').write_text('-- Generated by tools/create_models.py; edit the authoring file, not this table.\nreturn '+lua(MODELS)+'\n')
 print('Authored',len(MODELS),'models /',sum(len(v['parts']) for v in MODELS.values()),'native geometric parts')
if __name__=='__main__':write()
