local function used_by_dead() return 1 end
local function used_by_live() return 2 end
local dead = {}
dead.x = 1
function dead.f() return used_by_dead() + dead.x end
local live = {}
function live.f() return used_by_live() end
return { f = live.f }
