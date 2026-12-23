local function inner() return debug.traceback("here") end
local function outer() local s = inner() return s end
print((outer()))
print(xpcall(function() error("oops") end, debug.traceback))
function named() print(debug.info(1, "sln")) print(debug.info(2, "sln")) return debug.info(1, "a") end
print(named()) print(debug.info(print, "sn")) print(debug.info(inner, "sln")) print(debug.info(50, "s"))
print(pcall(debug.info, 1, "x")) print(pcall(debug.info, 1, "ss")) print(pcall(debug.info, -1, "s")) print(pcall(debug.info))
local co = coroutine.create(function() coroutine.yield() end) coroutine.resume(co) print(debug.traceback(co)) print(debug.traceback(co, "msg"))
local dead = coroutine.create(function()
    error("dies") end) coroutine.resume(dead) print(debug.traceback(dead))
