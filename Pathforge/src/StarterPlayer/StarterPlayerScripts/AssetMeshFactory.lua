-- Client-only content: Content.fromObject does not replicate from the server.
-- Every successful mesh is shared by clones; one serial worker bounds allocation.
local RS=game:GetService("ReplicatedStorage")
local AssetService=game:GetService("AssetService")
local Decode=require(RS.Shared.PackedAssetData)
local Sources=RS.Shared:WaitForChild("ImportedAssets")
local F={cache={},queue={},working=false,disabled=false}
local function piece(model,name,size,position,color,shape)
 local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=CFrame.new(position);p.Color=Color3.fromRGB(table.unpack(color));p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
 if shape then p.Shape=shape end;p.Material=Enum.Material.SmoothPlastic;p.Parent=model;return p
end
function F.build(data,kind)
 local vertices,triangles=Decode.geometry(data)
 local editable=assert(AssetService:CreateEditableMesh(),"Mesh API disabled or memory budget exhausted")
 local ok,result=pcall(function()
  local ids,colors={},{}
  for i=0,data.vertexCount-1 do
   local at=i*6;local p={}
   for axis=1,3 do p[axis]=(buffer.readu16(vertices,at+(axis-1)*2)/65535-.5)*data.size[axis] end
   ids[i+1]=editable:AddVertex(Vector3.new(table.unpack(p)))
  end
  for i,c in ipairs(data.colors) do colors[i]=editable:AddColor(Color3.new(table.unpack(c)),1) end
  for i=0,data.triangleCount-1 do
   local at=i*7;local face=editable:AddTriangle(ids[buffer.readu16(triangles,at)+1],ids[buffer.readu16(triangles,at+2)+1],ids[buffer.readu16(triangles,at+4)+1])
   local color=colors[buffer.readu8(triangles,at+6)+1];editable:SetFaceColors(face,{color,color,color})
   local normal=editable:AddNormal();editable:SetFaceNormals(face,{normal,normal,normal})
  end
  local mesh=AssetService:CreateMeshPartAsync(Content.fromObject(editable),{CollisionFidelity=Enum.CollisionFidelity.Box,RenderFidelity=Enum.RenderFidelity.Automatic})
  assert(mesh,"MeshPart creation failed")
  mesh.Name="ImportedMesh";mesh.Size=Vector3.new(table.unpack(data.size));mesh.CFrame=CFrame.new(0,data.size[2]/2,0)
  mesh.Color=Color3.new(1,1,1);mesh.Anchored=true;mesh.CanCollide=false;mesh.CanTouch=false;mesh.CanQuery=false;mesh.Material=Enum.Material.SmoothPlastic
  local model=Instance.new("Model");model.Name=kind.."Art"
  local root=piece(model,"Root",Vector3.new(.1,.1,.1),Vector3.zero,{0,0,0});root.Transparency=1;root.CastShadow=false;model.PrimaryPart=root
  mesh.Parent=model;model:SetAttribute("ImportedHeight",data.size[2]);return model
 end)
 if not ok then editable:Destroy();error(result) end
 return result,editable -- retain backing object while its clones are visible
end
function F.request(kind,callback)
 local source=Sources:FindFirstChild(kind)
 if not source then callback(nil);return end
 local entry=F.cache[kind]
 if entry then
  if entry.status=="loading" then table.insert(entry.callbacks,callback) else callback(entry.model) end
  return
 end
 if F.disabled then callback(nil);return end
 F.cache[kind]={status="loading",callbacks={callback}};table.insert(F.queue,{kind=kind,source=source})
 if F.working then return end;F.working=true
 task.spawn(function()
  while #F.queue>0 do
   local job=table.remove(F.queue,1);local current=F.cache[job.kind]
   local ok,model,backing=false,nil,nil
   if not F.disabled then ok,model,backing=pcall(function() return F.build(require(job.source),job.kind) end) end
   current.status=ok and "ready" or "failed";current.model=ok and model or nil;current.backing=backing
   if not ok and not F.disabled then
    -- Do not repeatedly allocate after an unsupported/disabled API or tight budget.
    F.disabled=true
    warn("Pathforge: imported art unavailable; native models retained. Enable Allow Mesh/Image APIs in Experience Settings > Security. "..tostring(model))
   end
   local callbacks=current.callbacks;current.callbacks=nil
   for _,fn in ipairs(callbacks) do local success,err=pcall(fn,current.model);if not success then warn("Pathforge art consumer: "..tostring(err)) end end
   task.wait()
  end
  F.working=false
 end)
end
return F
