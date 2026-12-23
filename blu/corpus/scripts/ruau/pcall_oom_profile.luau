-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
--
-- Ruau-owned conformance script.
-- Source: upstream/conformance/pcall.luau, reduced production-safe allocation
-- failure coverage from lines 170-200.
--
-- The upstream script expects the Luau C++ harness's exact OOM string
-- ("not enough memory"). Ruau uses a typed memory category and the product
-- string "memory limit exceeded" instead. This owned script runs under an
-- explicit conformance-only memory cap and preserves the in-scope production
-- contract: protected calls catch large allocation failures, xpcall handlers
-- can transform or fail while handling them, OOM after a yield unwinds through
-- protected continuations, and coroutine.close reports a suspended thread's
-- retained memory failure.
--
-- Omitted:
--   * lines 131-145: `cxxthrow` and `resumeerror` harness helpers.
--   * lines 147-169: stack exhaustion covered by `pcall_stack_profile.luau`.
--   * lines 202-285: upvalue-closing cases covered by `pcall_upvalues.luau`.
--
-- Execution features: none. Compiler flags: none. RuntimeCapabilities: production.
-- Conformance-only limits: max memory bytes = 1 MiB.

print("testing pcall/xpcall OOM-profile reductions from pcall.luau")

local function checkresults(expected, ...)
  local t = table.pack(...)
  assert(t.n == #expected, "count: " .. t.n .. " expected " .. #expected)
  for i = 1, t.n do
    local actual = tostring(t[i])
    local wanted = tostring(expected[i])
    assert(t[i] == expected[i], "index " .. i .. ": " .. actual .. " expected " .. wanted)
  end
end

local function checkerrorcontains(needle, ...)
  local t = table.pack(...)
  assert(t.n == 2)
  assert(t[1] == false)
  assert(type(t[2]) == "string")
  assert(string.find(t[2], needle, 1, true), t[2])
end

local function checkresultscontains(needle, ...)
  local t = table.pack(...)
  assert(t.n == 2)
  assert(t[1] == false)
  assert(type(t[2]) == "string")
  assert(string.find(t[2], needle, 1, true), t[2])
end

local function allocate_large_table()
  table.create(1e6)
end

-- Large allocation failures are catchable through protected calls.
checkerrorcontains("memory limit exceeded", pcall(allocate_large_table))

-- xpcall handlers can transform allocation errors without allocating.
checkresults({ false, "oops" }, xpcall(allocate_large_table, function(e)
  return "oops"
end))

-- A handler allocation failure after an ordinary runtime error becomes the
-- fixed handler-failure result.
checkresults({ false, "error in error handling" }, xpcall(function()
  error("oops")
end, allocate_large_table))

-- If both the protected function and the handler hit memory failure, preserve
-- the original memory failure instead of replacing it with handler failure.
checkresultscontains("memory limit exceeded", xpcall(allocate_large_table, allocate_large_table))

local function yield_then_allocate()
  coroutine.yield()
  allocate_large_table()
end

local yieldwithsameresult = coroutine.wrap(function()
  checkresultscontains("memory limit exceeded", pcall(yield_then_allocate))
  checkresultscontains("memory limit exceeded", xpcall(yield_then_allocate, function(e)
    return e
  end))
  checkresults({ false, "oops" }, xpcall(yield_then_allocate, function(e)
    return "oops"
  end))
  checkresults({ false, "error in error handling" }, xpcall(function()
    coroutine.yield()
    error("oops")
  end, allocate_large_table))
  checkresultscontains("memory limit exceeded", xpcall(yield_then_allocate, allocate_large_table))
  return 1
end)

while yieldwithsameresult() ~= 1 do
end

local co = coroutine.create(allocate_large_table)
local ok, err = coroutine.resume(co)
assert(ok == false)
assert(type(err) == "string")
assert(string.find(err, "memory limit exceeded", 1, true), err)
checkresultscontains("memory limit exceeded", coroutine.close(co))

return "OK"
