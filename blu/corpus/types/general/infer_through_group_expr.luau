
local function f(a: (number, number) -> number) return a(1, 3) end
f(((function(a, b) return a + b end)))
    