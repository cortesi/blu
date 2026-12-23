local function f(a, b, c)
    local x = a and b
    local y = a or 1
    local z = a and b or c
    local w = a.x or b.y
    local v = (a == b and c) or not a
    a = a or {}
    b = b and b.next
    return x and y or z, w, v
end
