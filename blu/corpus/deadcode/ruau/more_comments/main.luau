local function why() return 1 end
--[[ not this one: dead-code: allow ]]
local function a() return 1 end
-- lint: allow style, dead-code
-- because it's for later
local function b() return why() end
local c = 1 -- dead-code: allow
local d = 1 -- dead-code: allowed

-- dead-code: allow

local function e() return 1 end
return {}
