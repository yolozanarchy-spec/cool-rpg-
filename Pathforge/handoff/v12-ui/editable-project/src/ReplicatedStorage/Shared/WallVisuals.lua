-- Logical shape classification, independent of visuals or physics.
local W={}
function W.mask(grid,x,z)
 local mask=0
 for i,d in ipairs({{0,-1},{1,0},{0,1},{-1,0}}) do
  local nx,nz=x+d[1],z+d[2]
  if nx>=1 and nz>=1 and nx<=grid.n and nz<=grid.n and grid.walls[grid:key(nx,nz)] then mask+=2^(i-1) end
 end
 return mask
end
function W.kind(mask)
 local n=0;for i=0,3 do if math.floor(mask/2^i)%2==1 then n+=1 end end
 if n==4 then return "Intersection" elseif n==3 then return "TJunction" elseif n==2 then return (mask==5 or mask==10) and "Straight" or "Corner" else return "End" end
end
return W
