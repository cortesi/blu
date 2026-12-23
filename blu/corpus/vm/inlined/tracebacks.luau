local function level(n) return debug.info(n, 'nlsa') end
local function mid(n)
    return level(n) end
print(level(1)) print(level(2))
print(mid(1)) print(mid(2))
print(mid(3))
local function f() return debug.info(1, 'f') end
print(f() == f)
local function trace() return (debug.traceback('x', 1)) end
local function two() return
    trace() .. '|' end
print(two())
local function co_trace() coroutine.yield(1) return 2 end
local co = coroutine.create(function() return (co_trace()) end)
coroutine.resume(co)
print(debug.traceback(co)) print(debug.info(co, 1, 'nl')) print(debug.info(co, 2, 'nl')) print(debug.info(co, 1, 'f') == co_trace)
local function lvl(n) error('e', n) end
local function outer(n)
    lvl(n) end
for n = 0, 4 do print(pcall(function()
    outer(n) end)) end
print(xpcall(function() outer(1) end, debug.traceback))
