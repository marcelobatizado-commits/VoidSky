-- FixusBot v17 loader (permanent mirror)
local base = "https://raw.githubusercontent.com/marcelobatizado-commits/VoidSky/main/"
local n = 4
local parts = {}
for i = 0, n-1 do
	local ok, body = pcall(function()
		return game:HttpGet(base .. "fixus_part_" .. i .. ".lua")
	end)
	if not ok or not body or #body < 10 then
		-- fallback uguu
		local ok2, body2 = pcall(function()
			return game:HttpGet("https://d.uguu.se/GZAWsXWfuMrk.lua")
		end)
		if ok2 and body2 then loadstring(body2)() return end
		error("Falha ao baixar FixusBot parte " .. i)
	end
	parts[#parts+1] = body
end
local fn, err = loadstring(table.concat(parts))
if not fn then error("loadstring: " .. tostring(err)) end
fn()
