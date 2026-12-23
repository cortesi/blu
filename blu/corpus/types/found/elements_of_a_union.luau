--!strict
local function either(a, b) if a then return a end return b end
local v = either(2, {})
v[1] = "a"
local u: unknown = 1
if type(u) == "table" then end
u[1] = 2
