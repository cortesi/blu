local function f(a, b, ...)
    local none
    local x, y = 1
    local p, q, r = a(), b()
    local s, t = ...
    local u = ...
    local extra = a, b()
    local alias = a
    x = alias
    none, y = y, none
    return none, x, y, p, q, r, s, t, u, extra
end
