
--!strict
local v: (number) -> (number) = nil :: any

local x = 3

xpcall(v, print, x)
    