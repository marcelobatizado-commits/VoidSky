-- FIXUS BOT v19 | sem equip spam | borda redonda | kill aura
-- made by fickus
-- Se as partes v19p0-2 existirem, carrega; senao avisa
local b = "https://raw.githubusercontent.com/marcelobatizado-commits/VoidSky/main/"
local ok, err = pcall(function()
	local t = {}
	for i = 0, 2 do
		local x = game:HttpGet(b .. "v19p" .. i .. ".lua")
		if not x or #x < 20 then error("parte " .. i) end
		t[#t + 1] = x
	end
	assert(loadstring(table.concat(t)))()
end)
if not ok then
	warn("[FIXUS] falha load partes: " .. tostring(err))
	warn("[FIXUS] baixe o arquivo fixusBot.lua e cole no Delta")
end
