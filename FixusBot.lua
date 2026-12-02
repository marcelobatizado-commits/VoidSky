-- FixusBot v20 | loadstring permanente
local b = "https://raw.githubusercontent.com/marcelobatizado-commits/VoidSky/main/"
local t = {}
for i = 0, 2 do
	local x = game:HttpGet(b .. "v20p" .. i .. ".lua")
	assert(x and #x > 20, "falha parte " .. i)
	t[#t + 1] = x
end
local fn, err = loadstring(table.concat(t))
if not fn then error(err) end
fn()
