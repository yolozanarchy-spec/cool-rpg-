local Routes=require(game:GetService("ReplicatedStorage").Shared.RoutePresentation)
local V={};V.__index=V
-- One reused built-in sound and a global throttle keep feedback bounded.
local cues={RoyalShot={1.35,.08},Pyromancer={.7,.08},Cryomancer={1.5,.06},Tesla={1.8,.08},Artillery={.55,.11},Brawler={.75,.08},Sniper={1.65,.10},Summon={1.25,.07},Critical={1.8,.16},Death={.60,.08},Heal={1.2,.06},Repair={1.05,.05},Income={1.9,.05},LevelUp={1.35,.20},StationComplete={1.5,.18},WaveComplete={.9,.20}}
local function part(parent,name,size,color)
 local p=Instance.new("Part");p.Name=name;p.Size=size;p.Color=color;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.Material=Enum.Material.Neon;p.CastShadow=false;p.Parent=parent;return p
end
local function beam(p,a,b,width)
 local length=(b-a).Magnitude;p.Size=Vector3.new(width,width,math.max(.02,length));p.CFrame=CFrame.lookAt((a+b)/2,b)
end
function V.new(config)
 local folder=Instance.new("Folder");folder.Name="PathforgeClientVisuals";folder.Parent=workspace
 local path=Instance.new("Folder");path.Name="ExpectedRoute";path.Parent=folder
 local range=Instance.new("Folder");range.Name="TowerRange";range.Parent=folder
 local preview=Instance.new("Folder");preview.Name="PlacementRadius";preview.Parent=folder
 local self=setmetatable({config=config,folder=folder,path=path,range=range,pathOn=true,pool={},quality="High",soundOn=true,activeLimit=60,soundAt=0},V)
 self.previewParts={}
 for _=1,40 do local p=part(preview,"PreviewRadius",Vector3.one,Color3.fromRGB(105,221,179));p.Transparency=1;table.insert(self.previewParts,p) end
 self.routeDots={};self.routeSegments={};self.routeStarts={};self.currentRoutes={}
 local sound=Instance.new("Sound");sound.Name="FeedbackChime";sound.SoundId="rbxasset://sounds/electronicpingshort.wav";sound.Volume=.20;sound.Parent=game:GetService("SoundService");self.sound=sound
 self.ghost=part(folder,"PlacementPreview",Vector3.new(3.8,.35,3.8),Color3.fromRGB(107,239,180));self.ghost.Transparency=1
 for _=1,60 do local p=part(folder,"AttackTrace",Vector3.one,Color3.fromRGB(255,222,138));p.Transparency=1;table.insert(self.pool,{part=p,life=0}) end
 return self
end
function V:pos(x,z,y) local c=self.config;return Vector3.new((x-(c.GridSize+1)/2)*c.CellSize,y,(z-(c.GridSize+1)/2)*c.CellSize) end
function V:placement(x,z,valid,rotation,mounted,radius)
 if not x then self.ghost.Transparency=1;for _,p in ipairs(self.previewParts) do p.Transparency=1 end;self.previewKey=nil;return end
 local key=x..":"..z..":"..tostring(radius)..":"..tostring(valid)
 if key~=self.previewKey then
  self.previewKey=key
  for i,p in ipairs(self.previewParts) do
   if radius and radius>0 then
    local a=(i-1)/#self.previewParts*math.pi*2;local b=i/#self.previewParts*math.pi*2;local center=self:pos(x,z,.22)
    beam(p,center+Vector3.new(math.cos(a)*radius,0,math.sin(a)*radius),center+Vector3.new(math.cos(b)*radius,0,math.sin(b)*radius),.12)
    p.Color=valid and Color3.fromRGB(105,221,179) or Color3.fromRGB(245,116,102);p.Transparency=.35
   else p.Transparency=1 end
  end
 end
 self.ghost.Color=if valid then Color3.fromRGB(105,239,176) else Color3.fromRGB(255,102,99)
 self.ghost.Transparency=.35;self.ghost.CFrame=CFrame.new(self:pos(x,z,mounted and 5.4 or .35))*CFrame.Angles(0,math.rad(rotation),0)
end
function V:updateState(state,selected)
 local plan=Routes.plan(state,self.config.GridSize,(self.config.MaxExtraPortals or 4)+1)
 self.currentRoutes=plan.routes
 if self.lastPhase=="Combat" and state.phase=="Victory" and state.siege then self:effects({{x=state.goal.x,z=state.goal.z,tx=state.goal.x,tz=state.goal.z,kind="WaveComplete"}}) end
 self.lastPhase=state.phase
 local pathKey=tostring(self.pathOn)..plan.key
 if pathKey~=self.pathKey then
  self.pathKey=pathKey
  for i,segment in ipairs(plan.segments) do
   local p=self.routeSegments[i]
   if not p then p=part(self.path,"PortalRouteSegment",Vector3.one,Color3.new(1,1,1));self.routeSegments[i]=p end
   local ax,az=(segment.a-1)%self.config.GridSize+1,math.floor((segment.a-1)/self.config.GridSize)+1
   local bx,bz=(segment.b-1)%self.config.GridSize+1,math.floor((segment.b-1)/self.config.GridSize)+1
   local color=segment.shared and Routes.SharedColor or Routes.color(segment.colorIndex);p.Color=Color3.new(table.unpack(color))
   beam(p,self:pos(ax,az,.16),self:pos(bx,bz,.16),.16);p.Transparency=self.pathOn and (segment.state=="Warning" and .5 or .25) or 1
   p:SetAttribute("SharedRoute",segment.shared)
  end
  for i=#plan.segments+1,#self.routeSegments do self.routeSegments[i].Transparency=1 end
  for i,route in ipairs(plan.routes) do
   local marker=self.routeStarts[i]
   if not marker then marker=part(self.path,"PortalRouteOrigin",Vector3.new(1.7,.08,1.7),Color3.new(1,1,1));self.routeStarts[i]=marker end
   local first=route.path[1];marker.Color=Color3.new(table.unpack(Routes.color(route.colorIndex)));marker:SetAttribute("PortalID",route.id)
   if first then marker.Position=self:pos((first-1)%self.config.GridSize+1,math.floor((first-1)/self.config.GridSize)+1,.42) end
   marker.Transparency=self.pathOn and first and .12 or 1
  end
  for i=#plan.routes+1,#self.routeStarts do self.routeStarts[i].Transparency=1 end
 end
 local tower=nil;if selected then for _,t in ipairs(state.towers) do if t.x==selected.x and t.z==selected.z then tower=t end end end
 local key=tower and tower.id..":"..tower.x..":"..tower.z..":"..tower.stats.Range or "none"
 if key~=self.rangeKey then
  self.rangeKey=key;self.range:ClearAllChildren()
  if tower and tower.kind~="King" and tower.stats.Range>0 then
   local center=self:pos(tower.x,tower.z,.25);local r=tower.stats.Range
   for i=1,64 do local a=(i-1)/64*math.pi*2;local b=i/64*math.pi*2
    local p=part(self.range,"Range",Vector3.one,Color3.fromRGB(129,216,246));p.Transparency=.25
    beam(p,center+Vector3.new(math.cos(a)*r,0,math.sin(a)*r),center+Vector3.new(math.cos(b)*r,0,math.sin(b)*r),.18)
   end
  end
 end
end
function V:effects(effects)
 for _,e in ipairs(effects) do
  local slot=nil
  for i,s in ipairs(self.pool) do if i>self.activeLimit then break end;if s.life<=0 then slot=s;break end end
  if not slot then break end
  local burst=e.kind=="Teleport" or e.kind=="PortalWarning" or e.kind=="Spikes" or e.kind=="AllyDeath" or e.kind=="Death" or e.kind=="LevelUp" or e.kind=="Income" or e.kind=="StationComplete" or e.kind=="Rally" or e.kind=="WaveComplete"
  slot.total=burst and .45 or .18;slot.life=slot.total;slot.burst=burst;slot.origin=self:pos(e.x,e.z,2)
  slot.part.Shape=burst and Enum.PartType.Ball or Enum.PartType.Block
  slot.part.Color=if e.kind=="Enemy" or e.kind=="Death" then Color3.fromRGB(255,142,108) elseif e.kind=="Repair" or e.kind=="Heal" or e.kind=="StationComplete" then Color3.fromRGB(107,238,180) elseif e.kind=="Sniper" or e.kind=="Chain" or e.kind=="RoyalShot" or e.kind=="AllyDeath" or e.kind=="Teleport" then Color3.fromRGB(140,217,255) elseif e.kind=="Summon" or e.kind=="Tesla" then Color3.fromRGB(197,158,250) elseif e.kind=="Pyromancer" or e.kind=="Artillery" or e.kind=="PortalWarning" or e.kind=="Spikes" then Color3.fromRGB(255,156,77) elseif e.kind=="Cryomancer" then Color3.fromRGB(155,235,255) else Color3.fromRGB(247,226,158)
  if burst then slot.part.Size=Vector3.one;slot.part.Position=slot.origin
  else beam(slot.part,self:pos(e.x,e.z,3),self:pos(e.tx,e.tz,2),e.kind=="Critical" and .3 or .15) end
  slot.part.Transparency=.15
  local cue=cues[e.kind]
  if self.soundOn and cue and os.clock()>self.soundAt then self.soundAt=os.clock()+.3;self.sound.PlaybackSpeed=cue[1];self.sound.Volume=cue[2];self.sound:Play() end
 end
end
function V:cycleQuality()
 self.quality=self.quality=="High" and "Medium" or self.quality=="Medium" and "Low" or "High"
 self.activeLimit=self.quality=="Low" and 18 or self.quality=="Medium" and 36 or 60
 game:GetService("Lighting").GlobalShadows=self.quality~="Low";return self.quality
end
function V:toggleSound() self.soundOn=not self.soundOn;return self.soundOn end
function V:clear()
 self.currentRoutes={};self.pathKey=nil;self.rangeKey=nil;self.previewKey=nil;self.lastPhase=nil
 for _,p in ipairs(self.routeSegments) do p.Transparency=1 end;for _,p in ipairs(self.routeStarts) do p.Transparency=1 end
 self.range:ClearAllChildren();self:placement(nil)
 for _,s in ipairs(self.pool) do s.life=0;s.part.Transparency=1 end
 for _,dot in ipairs(self.routeDots) do dot.Transparency=1 end
 self.sound:Stop()
end
function V:update(dt)
 for _,s in ipairs(self.pool) do if s.life>0 then
  s.life=math.max(0,s.life-dt);s.part.Transparency=1-s.life/(s.total or .18)
  if s.burst then local size=1+(1-s.life/s.total)*2;s.part.Size=Vector3.one*size;s.part.Position=s.origin+Vector3.new(0,(1-s.life/s.total)*1.2,0) end
 end end
 local now=os.clock();local used=0
 if self.pathOn and self.quality~="Low" then
  for _,route in ipairs(self.currentRoutes or {}) do local path=route.path
   if #path>1 then for i=1,16 do
    used+=1;local dot=self.routeDots[used]
    if not dot then dot=part(self.folder,"Portal route mote",Vector3.new(.45,.18,.45),Color3.new(1,1,1));self.routeDots[used]=dot end
    local step=(now*2+(route.colorIndex-1)*.31+i*(#path/16))%(#path-1)+1;local at=math.floor(step);local alpha=step-at
    local a,b=path[at],path[at+1];local n=self.config.GridSize
    local x1,z1=(a-1)%n+1,math.floor((a-1)/n)+1;local x2,z2=(b-1)%n+1,math.floor((b-1)/n)+1
    dot.Position=self:pos(x1+(x2-x1)*alpha,z1+(z2-z1)*alpha,.23);dot.Color=Color3.new(table.unpack(Routes.color(route.colorIndex)));dot.Transparency=route.state=="Warning" and .45 or .15
   end end
  end
 end
 for i=used+1,#self.routeDots do self.routeDots[i].Transparency=1 end
end
return V
