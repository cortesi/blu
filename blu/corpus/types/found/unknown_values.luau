--!strict
local function f(a: unknown)
    a[1] = 2
    print(#a)
    assert(a)
    print(#a)
end
f(1)
