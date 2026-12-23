--!strict
local function h(n: number) local x: number = h(n - 1) end
local function twice(n: number)
    twice(n)
    local x: number = twice(n)
end
function g(n: number) local x: number = g(n) end
local function other(n: number) local x: number = other("a") end
