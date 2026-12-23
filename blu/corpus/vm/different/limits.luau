-- The handler of `xpcall` gets some room when the stack is full. In Ruau it fails.
local function r(n) return r(n + 1) + 1 end print(xpcall(r, function(m) return "over " .. m end, 1))
-- Yielding outside a coroutine is an ordinary error. In Ruau it ends the script, though `isyieldable` is true.
print(coroutine.isyieldable()) print(pcall(coroutine.yield, 1)) print(pcall(function() coroutine.yield() end))
