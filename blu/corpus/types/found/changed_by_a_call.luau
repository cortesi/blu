--!strict
local n = 1
local function change() n = "a" end
change()
print(n + 1)
local f: (() -> ())? = function() end
local function clear() f = nil end
if f then
    f()
    clear()
    f()
end
