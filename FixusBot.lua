-- FixusBot v20
local b="https://raw.githubusercontent.com/marcelobatizado-commits/VoidSky/main/"
local a=game:HttpGet(b.."v20a.lua")
local d=game:HttpGet(b.."v20b.lua")
assert(a and d and #a>50 and #d>50, "download fail")
assert(loadstring(a..d))()
