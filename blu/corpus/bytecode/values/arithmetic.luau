local function f(a, b)
    local c = a + 1
    local d = 2 - b
    local e = 10 / a
    local g = 3 * a
    return (a + b) * (c - d) // e % g ^ 2, -a, #b, a .. b .. "x" .. c
end
