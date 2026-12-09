-- A tagged cosmetic anchor plus native fallback geometry. No navigation entries.
local D={}
function D.anchor(parent,kind,cf)
 local model=Instance.new("Model");model.Name=kind
 local root=Instance.new("Part");root.Name="Root";root.Size=Vector3.new(.1,.1,.1);root.CFrame=cf;root.Transparency=1;root.Anchored=true;root.CanCollide=false;root.CanTouch=false;root.CanQuery=false;root.CastShadow=false;root.Parent=model
 model.PrimaryPart=root;model:SetAttribute("ArtKind",kind);model:SetAttribute("StaticImportedArt",true);model.Parent=parent
 return model
end
function D.building(parent,kind,position)
 local model=D.anchor(parent,kind,CFrame.new(position))
 local body=Instance.new("Part");body.Name="Fallback building";body.Size=Vector3.new(6,4,5);body.Position=position+Vector3.new(0,2,0);body.Color=Color3.fromRGB(145,133,111);body.Anchored=true;body.CanCollide=false;body.CanTouch=false;body.CanQuery=false;body.Parent=model
 local roof=body:Clone();roof.Name="Fallback roof";roof.Size=Vector3.new(7,.6,6);roof.Position=position+Vector3.new(0,4.3,0);roof.Color=Color3.fromRGB(95,113,130);roof.Parent=model
 return model
end
return D
