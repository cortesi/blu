--!strict
local function object(m: any)
    local t = setmetatable({a = 1}, m)
    t:go()
    local n: number = t.x + t
    t(n, t.a)
end
local function either(m: any)
    local t = setmetatable({}, if m then m else {})
    t:go()
end
