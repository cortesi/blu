-- A module can yield while it loads. Another coroutine that wants it waits.
local function step(co, ...)
    print(coroutine.status(co), coroutine.resume(co, ...))
end
local a = coroutine.create(function() return "a got", require("slow") end)
local b = coroutine.create(function() return "b got", require("slow") end)
step(a)
step(b)
print(pcall(require, "slow"))
step(a, "x")
step(b)
print(coroutine.status(a), coroutine.status(b), require("slow"))

-- A module whose coroutine is closed can be loaded again.
local c = coroutine.create(function() return require("stuck") end)
step(c)
coroutine.close(c)
local d = coroutine.create(function() return require("stuck") end)
step(d)
step(d)
print(require("stuck"))
