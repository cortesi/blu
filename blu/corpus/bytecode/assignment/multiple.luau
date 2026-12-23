local function f(a, b, t)
    a, b = b, a
    a, t.x = t.x, a
    a, t[a] = 1, 2
    a, b, t = f()
    a, b = 1, 2, f()
    a, b, t.y = nil
    t, t.x = t.y, t.z
    a, b = f(a), { b }
    g, h = a, b
end
