-- Small functions that turn into code of their caller can yield like others.
local m = setmetatable({}, {__add = function(a, b) return coroutine.yield(b) end, __index = function(t, k) return coroutine.yield(k) end})
local function add(a, b) return a + b end
local function key(a, k)
    return a[k] end
local function both() return add(m, 1), key(m, 'k') end
local co = coroutine.create(function() local a, b = both() return a, b, add(1, 1) end)
print(coroutine.resume(co))
print(coroutine.resume(co, 'sum'))
print(debug.traceback(co))
print(coroutine.resume(co, 'value'))
