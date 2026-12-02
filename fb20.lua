-- FixusBot v20 loader
local b="https://cdn.jsdelivr.net/gh/marcelobatizado-commits/VoidSky@main/"
local t={}
for i=0,2 do
	local x=game:HttpGet(b.."fb20p"..i..".lua")
	assert(x and #x>50,"falha parte "..i)
	t[#t+1]=x
end
local fn,err=loadstring(table.concat(t))
if not fn then error(err) end
fn()
