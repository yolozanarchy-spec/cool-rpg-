local G={}
function G.key(x,z,n) return (z-1)*n+x end
function G.coords(k,n) return (k-1)%n+1,math.floor((k-1)/n)+1 end
function G.valid(x,z,n) return type(x)=="number" and type(z)=="number" and x==x and z==z and x%1==0 and z%1==0 and x>=1 and z>=1 and x<=n and z<=n end
function G.neighbors(k,n)
 local x,z=G.coords(k,n);local out={}
 if x>1 then table.insert(out,k-1) end;if x<n then table.insert(out,k+1) end
 if z>1 then table.insert(out,k-n) end;if z<n then table.insert(out,k+n) end
 return out
end
function G.distance(a,b) return math.sqrt((a.x-b.x)^2+(a.z-b.z)^2) end
return G
