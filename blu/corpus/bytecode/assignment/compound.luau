local up = 1
local function f(a, t, k)
    a += 1
    a -= a
    t.x *= 2
    t[k] /= a
    t[1] //= 3
    t[k + 1] %= a + 1
    up ^= 2
    total ..= "x" .. a .. k
    a ..= "y"
    f(t).n += 1
end
up = 2
