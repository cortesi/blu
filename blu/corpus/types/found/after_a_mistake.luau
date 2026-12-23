--!strict
type function refuse(t)
    error("no")
end
local x: refuse<number> = 1
local function take(a: refuse<string>) end
take("a")
local y = "x" + unknown_
local z = unknown_ * "x"
local u = "x" + 1
