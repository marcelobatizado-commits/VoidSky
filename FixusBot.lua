-- FixusBot v19 | sem equip spam | borda redonda
local base = "https://raw.githubusercontent.com/marcelobatizado-commits/VoidSky/main/"
local n = 5
local parts = {}
for i = 0, n-1 do
	local body = game:HttpGet(base .. "fp" .. i .. ".lua")
	if not body or #body < 10 then error("falha parte " .. i) end
	parts[#parts+1] = body
end
local fn, err = loadstring(table.concat(parts))
if not fn then error(err) end
fn()
