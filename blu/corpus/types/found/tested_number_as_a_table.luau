--!strict
local function given(a) if a then return a end end
local function field(a) if a then return a.x end end
local n = given(0)
field(n)
