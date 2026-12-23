local function f(a, ...)
    local empty = {}
    local list = { 1, 2, a }
    local record = { x = 1, y = a, z = "text", x = 2 }
    local mixed = { 1, k = a, 2, [a] = 3, ["name"] = 4, [5] = 5, [300] = 6 }
    local numbered = { [1] = "a", [2] = "b", [3] = "c" }
    local rest = { a, ... }
    local called = { f() }
    local single = { (f()) }
    local nested = { inner = { 1, { a } }, run = function() return a end }
    return { a, b = 1 }
end
