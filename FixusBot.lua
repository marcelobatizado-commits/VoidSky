local b="https://raw.githubusercontent.com/marcelobatizado-commits/VoidSky/main/"
local t={}
for i=0,4 do
 local x=game:HttpGet(b.."q"..i..".lua")
 assert(x and #x>10,"q"..i)
 t[#t+1]=x
end
assert(loadstring(table.concat(t)))()
