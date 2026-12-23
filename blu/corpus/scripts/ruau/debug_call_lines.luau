-- This file is part of Ruau's VM conformance suite.
--
-- Ruau-owned conformance script.
-- Source: Ruau original. `debug.info` and `debug.traceback` give a frame that
-- is in a call the line of the call, which is the line where the called
-- expression ends, not the line of the last argument. The frame is the caller
-- of the debug function, a frame below it, the frame of a coroutine that
-- resumes another or that yielded, or the frame of a call that failed. Each
-- case puts the call and its last argument on different lines.
--
-- The script prints each line as an offset from a line that it reads with a
-- call on one line, so the output does not depend on the layout of this file.
-- The upstream CLI prints the same offsets.
--
-- Omitted: a level that counts a builtin, such as the level of `pcall` in the
-- function that it calls. Ruau counts only Luau frames as levels.
--
-- Execution features: none. Compiler flags: none. RuntimeCapabilities: production.
-- Conformance-only limits: none.

print("testing the line of a frame in a call that spans lines")

-- The lines of the Luau frames of a traceback, innermost first. A frame of a
-- builtin has no line.
local function lines(traceback)
    local out = {}
    for line in string.gmatch(traceback, ":(%d+)") do
        table.insert(out, tonumber(line))
    end
    return out
end

-- Prints the offset of `line` from `base`, and checks it.
local function check(name, line, base, offset)
    print(name, line - base)
    assert(line - base == offset, name)
end

-- The caller of the debug function.
local function direct()
    local base = debug.info(1, "l")
    local a = debug.info(
        1,
        "l")
    local b, c = debug.info(1, "l"), debug.info(
        1, "l")
    local traceback = debug.traceback(
        "",
        1)
    check("call on three lines", a, base, 1)
    check("first call of a line", b, base, 4)
    check("second call of a line", c, base, 4)
    check("traceback", lines(traceback)[1], base, 6)
end
direct()

-- The frames below the caller.
local outer_base
local function callee()
    return debug.info(2, "l"), debug.info(
        3, "l"), lines(debug.traceback(
        ))
end
local function middle()
    local base = debug.info(1, "l")
    local second, third, traceback = callee(
        )
    check("level 2", second, base, 1)
    check("level 3", third, outer_base, 1)
    check("traceback level 2", traceback[2], base, 1)
    check("traceback level 3", traceback[3], outer_base, 1)
end
outer_base = debug.info(1, "l")
middle(
    )

-- A metamethod, a protected function, and a coroutine that ask for their own
-- line.
local base
local mt = { __index = function()
    base = debug.info(1, "l")
    return debug.info(
        1, "l")
end }
check("metamethod", setmetatable({}, mt).field, base, 1)
local _, protected = pcall(function()
    base = debug.info(1, "l")
    return debug.info(
        1, "l")
end)
check("protected function", protected, base, 1)
local co = coroutine.create(function()
    base = debug.info(1, "l")
    local line = debug.info(
        1, "l")
    coroutine.yield(
        line)
end)
local _, resumed = coroutine.resume(co)
check("coroutine", resumed, base, 1)

-- The coroutine waits in its yield, which is three lines below its base.
check("suspended coroutine", debug.info(co, 1, "l"), base, 3)
check("suspended coroutine traceback", lines(debug.traceback(co))[1], base, 3)

-- A coroutine that resumes another waits in the call of `coroutine.resume`.
local outer
local inner = coroutine.create(function()
    return debug.info(outer, 1, "l"), lines(debug.traceback(outer))[1]
end)
outer = coroutine.create(function()
    base = debug.info(1, "l")
    local _, line, traced = coroutine.resume(
        inner)
    return line, traced
end)
local _, resuming, resuming_traced = coroutine.resume(outer)
check("resuming coroutine", resuming, base, 1)
check("resuming coroutine traceback", resuming_traced, base, 1)

-- A builtin message handler runs above the frame of the call that failed. The
-- first line of its result is that of the message.
local function fails()
    base = debug.info(1, "l")
    error(
        "boom")
end
local ok, traceback = xpcall(fails, debug.traceback)
assert(not ok)
check("message", lines(traceback)[1], base, 1)
check("message handler", lines(traceback)[2], base, 1)

-- A coroutine that failed keeps the frame of the call that failed.
local failed = coroutine.create(fails)
local ok2 = coroutine.resume(failed)
assert(not ok2)
check("failed coroutine", lines(debug.traceback(failed))[1], base, 1)

return "OK"
