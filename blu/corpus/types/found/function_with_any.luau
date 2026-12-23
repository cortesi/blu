--!strict
local function f() end
local x: any = 1
local y = f + x
local z = x .. f
f += x
