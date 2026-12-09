-- Shared small icons, with native text remaining the accessible action label.
local RS=game:GetService("ReplicatedStorage")
local AssetService=game:GetService("AssetService")
local Decode=require(RS.Shared.PackedAssetData)
local Data=require(RS.Shared.KenneyUIData)
local K={cache={},disabled=false}
function K.add(parent,key)
 local data=Data[key];if not data or K.disabled then return end
 local entry=K.cache[key]
 if not entry then
  local image
  local ok,result=pcall(function()
   image=assert(AssetService:CreateEditableImage({Size=Vector2.new(data.width,data.height)}),"Image API unavailable")
   local pixels=Decode.base64(data.pixels);assert(buffer.len(pixels)==data.width*data.height*4,"Invalid icon pixels")
   image:WritePixelsBuffer(Vector2.zero,Vector2.new(data.width,data.height),pixels)
   return Content.fromObject(image)
  end)
  if not ok then if image then image:Destroy() end;K.disabled=true;return end
  entry={image=image,content=result};K.cache[key]=entry
 end
 local icon=Instance.new("ImageLabel");icon.Name="Kenney"..key;icon.BackgroundTransparency=1;icon.Size=UDim2.fromOffset(14,14);icon.AnchorPoint=Vector2.new(0,.5);icon.Position=UDim2.new(0,8,.5,0)
 icon.ImageContent=entry.content;icon.ImageColor3=parent.TextColor3;icon.ImageTransparency=parent.TextTransparency;icon.ScaleType=Enum.ScaleType.Fit;icon.Active=false;icon.Parent=parent
 parent:GetPropertyChangedSignal("TextTransparency"):Connect(function() icon.ImageTransparency=parent.TextTransparency end)
 local padding=Instance.new("UIPadding");padding.PaddingLeft=UDim.new(0,24);padding.PaddingRight=UDim.new(0,4);padding.Parent=parent
 return icon
end
function K.forLabel(value)
 if value:find("CLOSE",1,true) or value=="CANCEL" then return "Close" end
 if value:find("CONFIRM",1,true) or value:find("APPLY",1,true) then return "Check" end
 if value:find("FAVORITE",1,true) then return "Star" end
 if value:find("AUTO SKIP",1,true) or value:find("REROLL",1,true) then return "Repeat" end
 if value=="START RUN" then return "Play" end
 if value=="NEXT" then return "Next" end
 if value=="BACK" then return "Back" end
 return nil
end
return K
