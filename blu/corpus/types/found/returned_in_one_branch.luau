--!strict
local function field(a) if a then return a.x end end
local n: number = field({x = 1})
field().y = 2
local function also(a) if a then return a.x end return nil end
local m: number? = also({x = 1})
