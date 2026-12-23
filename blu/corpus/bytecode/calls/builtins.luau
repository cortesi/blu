local floor = math.floor
local function f(a, b, c, ...)
    local x = math.max(a, b) + math.floor(a) + floor(b)
    local y = math.min(a, 1), bit32.extract(a, 4, 8), bit32.extract(a, b, c)
    assert(a == b)
    table.insert(a, b)
    string.sub(a, 1, -2)
    print(select("#", ...), select(2, ...), select(a, ...))
    print(math.max(a, b, c), math.max(a, b, c, 4), math.max(f()), type(a) == "string")
    return math.abs(x)
end
