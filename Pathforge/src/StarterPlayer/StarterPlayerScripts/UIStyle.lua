-- Flat native controls with a small optional Kenney CC0 icon set.
local Icons=require(script.Parent.KenneyUI)
local S={}
S.colors={background=Color3.fromRGB(27,30,35),surface=Color3.fromRGB(36,40,46),button=Color3.fromRGB(52,58,66),selected=Color3.fromRGB(62,91,119),text=Color3.fromRGB(239,241,244),muted=Color3.fromRGB(180,188,198),accent=Color3.fromRGB(118,169,214),line=Color3.fromRGB(76,84,95),danger=Color3.fromRGB(159,72,72)}
local marks={Farsighted="RG",HeavyHitter="DM",Berserker="AS",Giant="HP",Prodigy="XP",Gambler="+1",Overcharged="OC",Efficient="$"}
function S.panel(parent,name,pos,size)
 local p=Instance.new("Frame");p.Name=name;p.Position=pos;p.Size=size;p.BackgroundColor3=S.colors.background;p.BorderSizePixel=0;p.Active=true;p.Parent=parent
 local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,4);corner.Parent=p
 local border=Instance.new("UIStroke");border.Color=S.colors.line;border.Thickness=1;border.Parent=p;return p
end
function S.text(parent,value,pos,size,font,color)
 local t=Instance.new("TextLabel");t.BackgroundTransparency=1;t.Position=pos;t.Size=size;t.Text=value;t.Font=Enum.Font.GothamMedium;t.TextSize=font or 13;t.TextColor3=color or S.colors.text;t.TextWrapped=true;t.TextXAlignment=Enum.TextXAlignment.Left;t.TextYAlignment=Enum.TextYAlignment.Center;t.Parent=parent;return t
end
function S.button(parent,value,pos,size,fn,color)
 local b=Instance.new("TextButton");b.Position=pos;b.Size=size;b.Text=value;b.Font=Enum.Font.GothamMedium;b.TextSize=12;b.TextColor3=S.colors.text;b.TextWrapped=true;b.BorderSizePixel=0;b.BackgroundColor3=color or S.colors.button;b.AutoButtonColor=true;b.Selectable=true;b.Parent=parent
 local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,3);corner.Parent=b;b.Activated:Connect(fn)
 local icon=Icons.forLabel(value);if icon and (size.X.Scale>0 or size.X.Offset>=100) then Icons.add(b,icon) end
 return b
end
function S.enabled(button,on) button.Active=on;button.Selectable=on;button.AutoButtonColor=on;button.TextTransparency=on and 0 or .5 end
function S.badge(parent,mutation,pos)
 local badge=S.text(parent,marks[mutation] or "--",pos,UDim2.fromOffset(25,21),10,S.colors.text);badge.Name="MutationBadge";badge.TextXAlignment=Enum.TextXAlignment.Center;badge.BackgroundTransparency=0;badge.BackgroundColor3=mutation and mutation~="" and S.colors.selected or S.colors.surface;return badge
end
function S.scroll(parent,name,pos,size)
 local f=Instance.new("ScrollingFrame");f.Name=name;f.Position=pos;f.Size=size;f.BackgroundTransparency=1;f.BorderSizePixel=0;f.ScrollBarThickness=5;f.ScrollBarImageColor3=S.colors.muted;f.ScrollingDirection=Enum.ScrollingDirection.Y;f.CanvasSize=UDim2.fromOffset(0,0);f.Parent=parent;return f
end
return S
