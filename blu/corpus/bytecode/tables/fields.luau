local function f(t, k)
    local a, b, c, d = t.x, t[1], t[k], t["y"]
    t.x, t[1], t[k] = 1, 2, 3
    t[256], t[257], t[0] = a, b, c
    t.a.b.c = t.d.e
    t[k + 1][k] = f(t).x
    return t().x, t()[k], (t[k + 1])[2]
end
