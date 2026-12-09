-- Native navy-and-gold UI, shared by hub, collection, combat and prompts.
local Icons=require(script.Parent.KenneyUI)
local S={}
S.colors={background=Color3.fromRGB(12,23,39),surface=Color3.fromRGB(19,35,55),button=Color3.fromRGB(25,43,64),selected=Color3.fromRGB(85,67,35),text=Color3.fromRGB(245,239,221),muted=Color3.fromRGB(178,193,210),accent=Color3.fromRGB(239,196,105),line=Color3.fromRGB(145,118,67),gold=Color3.fromRGB(225,177,76),purple=Color3.fromRGB(102,65,143),danger=Color3.fromRGB(140,65,67)}
local marks={Farsighted="RG",HeavyHitter="DM",Berserker="AS",Giant="HP",Prodigy="XP",Gambler="+1",Overcharged="OC",Efficient="$"}
function S.panel(parent,name,pos,size)
 local p=Instance.new("Frame");p.Name=name;p.Position=pos;p.Size=size;p.BackgroundColor3=S.colors.background;p.BorderSizePixel=0;p.Active=true;p.Parent=parent
 local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,7);corner.Parent=p
 local border=Instance.new("UIStroke");border.Name="GoldBorder";border.Color=S.colors.line;border.Thickness=1.5;border.Parent=p;return p
end
function S.text(parent,value,pos,size,font,color)
 local t=Instance.new("TextLabel");t.BackgroundTransparency=1;t.Position=pos;t.Size=size;t.Text=value;t.Font=Enum.Font.GothamMedium;t.TextSize=font or 13;t.TextColor3=color or S.colors.text;t.TextWrapped=true;t.TextXAlignment=Enum.TextXAlignment.Left;t.TextYAlignment=Enum.TextYAlignment.Center;t.Parent=parent;return t
end
function S.button(parent,value,pos,size,fn,color)
 local b=Instance.new("TextButton");b.Position=pos;b.Size=size;b.Text=value;b.Font=Enum.Font.GothamBold;b.TextSize=13;b.TextColor3=S.colors.text;b.TextWrapped=true;b.BorderSizePixel=0;b.BackgroundColor3=color or S.colors.button;b.AutoButtonColor=true;b.Selectable=true;b.Parent=parent
 local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,5);corner.Parent=b
 local border=Instance.new("UIStroke");border.Name="GoldBorder";border.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;border.Color=S.colors.line;border.Thickness=1;border.Parent=b;b.Activated:Connect(fn)
 local icon=Icons.forLabel(value);if icon and (size.X.Scale>0 or size.X.Offset>=100) then Icons.add(b,icon) end
 return b
end
function S.title(parent,value,pos,size,font)
 local t=S.text(parent,value,pos,size,font or 26,S.colors.accent);t.Font=Enum.Font.Garamond;t.TextXAlignment=Enum.TextXAlignment.Center;return t
end
function S.select(button,on)
 button.BackgroundColor3=on and S.colors.selected or S.colors.button
 local border=button:FindFirstChild("GoldBorder");if border then border.Color=on and S.colors.gold or S.colors.line;border.Thickness=on and 2 or 1 end
end
function S.primary(button)
 button.BackgroundColor3=S.colors.gold;button.TextColor3=S.colors.background
 local border=button:FindFirstChild("GoldBorder");if border then border.Color=S.colors.accent;border.Thickness=2 end
end
function S.enabled(button,on) button.Active=on;button.Selectable=on;button.AutoButtonColor=on;button.TextTransparency=on and 0 or .5 end
function S.badge(parent,mutation,pos)
 local badge=S.text(parent,marks[mutation] or "--",pos,UDim2.fromOffset(25,21),10,S.colors.text);badge.Name="MutationBadge";badge.TextXAlignment=Enum.TextXAlignment.Center;badge.BackgroundTransparency=0;badge.BackgroundColor3=mutation and mutation~="" and S.colors.selected or S.colors.surface;return badge
end
function S.scroll(parent,name,pos,size)
 local f=Instance.new("ScrollingFrame");f.Name=name;f.Position=pos;f.Size=size;f.BackgroundTransparency=1;f.BorderSizePixel=0;f.ScrollBarThickness=5;f.ScrollBarImageColor3=S.colors.muted;f.ScrollingDirection=Enum.ScrollingDirection.Y;f.CanvasSize=UDim2.fromOffset(0,0);f.Parent=parent;return f
end
return S
