-- A metamethod sees a variable that is cleared and set again around it.
local x = 1
local m = setmetatable({}, {__add = function(a, b) return x end, __index = function() return x end})
local function test()
    x = nil
    local y = m + 1
    x = 2
    x = nil
    local z = m.k
    x = 3
    return y, z, m + 1
end
print(test())
x = nil
local y = m + 1
x = 2
print(y, m + 1)
