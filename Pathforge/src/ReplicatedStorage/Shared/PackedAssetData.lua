-- Small, dependency-free decoder for our generated, bounded geometry buffers.
local D={}
local alphabet="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local digits={};for i=1,#alphabet do digits[string.byte(alphabet,i)]=i-1 end
function D.base64(value)
 assert(#value%4==0,"Invalid base64 length")
 local padding=value:sub(-2)=="==" and 2 or value:sub(-1)=="=" and 1 or 0
 local result=buffer.create(#value/4*3-padding);local at=0
 for i=1,#value,4 do
  local a=assert(digits[value:byte(i)],"Invalid base64 digit");local b=assert(digits[value:byte(i+1)],"Invalid base64 digit")
  local c=value:sub(i+2,i+2)=="=" and 0 or assert(digits[value:byte(i+2)],"Invalid base64 digit")
  local d=value:sub(i+3,i+3)=="=" and 0 or assert(digits[value:byte(i+3)],"Invalid base64 digit")
  local word=a*262144+b*4096+c*64+d
  for shift=16,0,-8 do if at<buffer.len(result) then buffer.writeu8(result,at,bit32.band(bit32.rshift(word,shift),255));at+=1 end end
 end
 return result
end
function D.geometry(data)
 assert(data.vertexCount>0 and data.vertexCount<65536 and data.triangleCount>0 and data.triangleCount<=20000,"Geometry budget exceeded")
 assert(#data.colors>0 and #data.colors<=255,"Invalid palette")
 for _,v in ipairs(data.size) do assert(v>0 and v<40,"Invalid mesh extent") end
 local vertices=D.base64(data.vertices);local triangles=D.base64(data.triangles)
 assert(buffer.len(vertices)==data.vertexCount*6 and buffer.len(triangles)==data.triangleCount*7,"Truncated geometry")
 for i=0,data.triangleCount-1 do
  local at=i*7
  for offset=0,4,2 do assert(buffer.readu16(triangles,at+offset)<data.vertexCount,"Invalid vertex index") end
  assert(buffer.readu8(triangles,at+6)<#data.colors,"Invalid color index")
 end
 return vertices,triangles
end
return D
