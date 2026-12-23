--!strict
local function f(b)
    local function set(a) a.x = b return a end
    print(set(b))
end
f(false)
