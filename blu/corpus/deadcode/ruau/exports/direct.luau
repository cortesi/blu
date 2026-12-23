local function live() return 1 end
local function test_only() return 2 end
local function dead() return 3 end
return { live = live, test_only = test_only, dead = dead }
