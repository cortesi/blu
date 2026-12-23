-- With getfenv
v = 'plain'
local function read() return v end
local function set(x) v = x end
local function lib(x) return tostring(x) end
print(read(), lib(1))
local old = getfenv(1)
local g = setmetatable({v = 'mine', tostring = function() return 'fake' end}, {__index = old})
loadstring([[local f, g = ... setfenv(f, g)]])(read, g)
print(read(), lib(1))
set('later') print(read(), v)
loadstring([[local f, g = ... setfenv(f, g)]])(lib, g)
print(lib(1), read())
local co = coroutine.wrap(function(a) local function y(z) return coroutine.yield(z) end local r = y(a) return r, y(r) end)
print(co(1)) print(co(2)) print(co(3))
-- A function that it calls changes its environment before it reads `v`.
local change = loadstring([[return function(f, g) setfenv(f, g) end]])()
local function late(f, g) if f then change(f, g) end return v end
print(late(), late(late, {v = 'changed'}), late())
local function level_two() loadstring([[setfenv(3, {v = 'above', print = print})]])() end
print(pcall(function() level_two() return v end))
