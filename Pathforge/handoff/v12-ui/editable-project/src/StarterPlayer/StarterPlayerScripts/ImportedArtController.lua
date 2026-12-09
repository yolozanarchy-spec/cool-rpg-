-- Visual replacements follow authoritative roots. They never enter navigation,
-- physics, damage, prompts, tower identity, inventory or ownership decisions.
local Factory=require(script.Parent.AssetMeshFactory)
local A={};A.__index=A
function A.new()
 local folder=Instance.new("Folder");folder.Name="PathforgeImportedArt";folder.Parent=workspace
 local self=setmetatable({models={},pending={},folder=folder,nextStep=0,quality="High"},A)
 local function bind(world)
  if world.Name~="Pathforge" and world.Name~="PathforgeLobby" then return end
  local function queue(o) if o:IsA("Model") then self.pending[o]=os.clock()+.3 end end
  for _,o in ipairs(world:GetDescendants()) do queue(o) end
  world.DescendantAdded:Connect(queue)
 end
 for _,world in ipairs(workspace:GetChildren()) do bind(world) end;workspace.ChildAdded:Connect(bind)
 return self
end
function A:capture(model)
 local kind=model:GetAttribute("ArtKind");local root=model.PrimaryPart
 if not kind or not root or not model:GetAttribute("StaticImportedArt") or self.models[model] then return end
 self.models[model]={loading=true,root=root}
 Factory.request(kind,function(template)
  local entry=self.models[model]
  if not template or not entry or not model.Parent or not root.Parent then self.models[model]=nil;return end
  local art=template:Clone();art:ScaleTo(model:GetScale());art:PivotTo(root.CFrame);art.Parent=self.folder
  entry.art=art;entry.loading=false;entry.last=root.Position;entry.movingUntil=0
  local function hide(p)
   if p:IsA("BasePart") and p~=root then p.LocalTransparencyModifier=1 end
  end
  for _,p in ipairs(model:GetDescendants()) do hide(p) end
  entry.added=model.DescendantAdded:Connect(hide);model:SetAttribute("ImportedArtActive",true)
 end)
end
function A:update()
 local now=os.clock()
 for model,ready in pairs(self.pending) do if now>=ready then self.pending[model]=nil;if model.Parent then self:capture(model) end end end
 local step=self.quality=="Low" and .1 or 1/30
 if now<self.nextStep then return end;self.nextStep=now+step
 for model,entry in pairs(self.models) do
  if not model.Parent or not entry.root.Parent then
   if entry.art then entry.art:Destroy() end;if entry.added then entry.added:Disconnect() end;self.models[model]=nil
  elseif entry.art then
   entry.art:PivotTo(entry.root.CFrame)
  end
 end
end
return A
