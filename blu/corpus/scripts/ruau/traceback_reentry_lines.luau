-- This file is part of Ruau's VM conformance suite.
--
-- Ruau-owned conformance script.
-- Source: Ruau original. A metamethod, a comparator of `table.sort`, and a
-- message handler of `xpcall` run above a frame that is still at the
-- instruction that called them. A traceback, `debug.info`, and an error level
-- give that frame the line of that instruction, not the line of the
-- instruction before it. Each case puts the two instructions on different
-- lines.
--
-- The script prints each line as an offset from the line that it expects, so
-- the output does not depend on the layout of this file. The upstream CLI
-- prints the same offsets.
--
-- Omitted: the callback of a host function, which needs an embedding host.
--
-- Execution features: none. Compiler flags: none. RuntimeCapabilities: production.
-- Conformance-only limits: none.

print("testing the lines of frames above native re-entry")

-- The lines of the Luau frames of a traceback, innermost first. A frame of a
-- builtin has no line.
local function lines(traceback)
    local out = {}
    for line in string.gmatch(traceback, ":(%d+)") do
        table.insert(out, tonumber(line))
    end
    return out
end

-- The traceback that the last callback took, and the line that `debug.info`
-- gave it for its caller.
local seen
local seen_caller

-- Checks that frame `index` of the last traceback is at line `expected`.
local function check(name, index, expected)
    local line = lines(seen)[index]
    print(name, line - expected)
    assert(line == expected, name)
end

-- Checks the traceback and the caller line that `record` took in a
-- metamethod. The VM calls a metamethod with no builtin between it and its
-- caller, so the caller is the third frame: `record` and the metamethod are
-- above it.
local function check_metamethod(name, expected)
    check(name, 3, expected)
    print(name .. " caller", seen_caller - expected)
    assert(seen_caller == expected, name)
end

local function record()
    seen = debug.traceback()
    seen_caller = debug.info(3, "l")
end

local mt = {}
mt.__add = function(a, b) record() return 1 end
mt.__index = function(t, k) record() return 1 end
mt.__newindex = function(t, k, v) record() end
mt.__lt = function(a, b) record() return true end
mt.__le = function(a, b) record() return true end
mt.__eq = function(a, b) record() return true end
mt.__concat = function(a, b) record() return "" end
mt.__len = function(a) record() return 1 end
mt.__unm = function(a) record() return 1 end
mt.__call = function(self, x) record() return 1 end
mt.__iter = function(self) record() return next, {} end

local function metamethods(a, b, x)
    local r
    local base = debug.info(1, "l")
    r = a + x
    check_metamethod("add", base + 1)
    r = a.field
    check_metamethod("index", base + 3)
    a.field = x
    check_metamethod("newindex", base + 5)
    r = a < b
    check_metamethod("lt", base + 7)
    r = a <= b
    check_metamethod("le", base + 9)
    r = a == b
    check_metamethod("eq", base + 11)
    r = a .. x
    check_metamethod("concat", base + 13)
    r = #a
    check_metamethod("len", base + 15)
    r = -a
    check_metamethod("unm", base + 17)
    r = a(
        x)
    check_metamethod("call", base + 19)
    for k, v in a do
    end
    check_metamethod("iter", base + 22)
    r = a[
        x]
    check_metamethod("index on two lines", base + 25)
    r = a
        + x
    check_metamethod("add on two lines", base + 28)
    return r
end
metamethods(setmetatable({}, mt), setmetatable({}, mt), 1)

-- A comparator runs above `table.sort`. The frame that calls `table.sort` is at
-- the call, and the instruction before the call loads the last argument.
local function sorter()
    local list = { 2, 1 }
    local base = debug.info(1, "l")
    table.sort(
        list,
        function(a, b)
            seen = debug.traceback()
            return a < b
        end)
    check("sort comparator", 2, base + 1)
end
sorter()

-- A message handler runs above the frames of the failure. The frame that
-- indexed is the third frame: the handler and the metamethod are above it.
local mark
local function indexes(a)
    mark = debug.info(1, "l")
    local r = a.field
    return r
end
mt.__index = function(t, k)
    error("in index")
end
local ok = xpcall(indexes, function(message)
    seen = debug.traceback()
    return message
end, setmetatable({}, mt))
assert(not ok)
check("xpcall handler", 3, mark + 1)

-- An error level names the frame that a metamethod runs above.
mt.__index = function(t, k)
    error("level two", 2)
end
local ok2, message = pcall(indexes, setmetatable({}, mt))
assert(not ok2)
local level_line = tonumber(string.match(message, ":(%d+): level two$"))
print("error level", level_line - (mark + 1))
assert(level_line == mark + 1)

-- A coroutine that failed keeps its frames. The frame that called `table.sort`
-- is below the comparator that raised.
local co = coroutine.create(function(list)
    mark = debug.info(1, "l")
    table.sort(
        list,
        function(a, b)
            error("in comparator")
        end)
end)
local ok3 = coroutine.resume(co, { 2, 1 })
assert(not ok3)
seen = debug.traceback(co)
check("failed coroutine", 2, mark + 1)

return "OK"
