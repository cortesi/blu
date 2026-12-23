-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
--
-- Ruau-owned conformance script.
-- Source: upstream/conformance/pcall.luau, the in-scope production-profile
-- pcall/xpcall/coroutine behavior from:
--   lines 4-58   (result helpers, basic pcall success/error cases)
--   lines 69-94  (pcall and nested pcall targets yielding through coroutines)
--   lines 96-130 (xpcall success/error/yield cases and dead-coroutine resume)
-- Error-location assertions are adapted away from exact upstream line numbers so
-- this owned script can keep its own header without fake padding.
--
-- Omitted:
--   * lines 59-67 and 147-200: stack-depth and OOM resource-profile cases.
--   * lines 131-145: `cxxthrow` and `resumeerror` harness helpers.
--   * lines 202-285: upvalue-closing cases covered by `pcall_upvalues.luau`.
--
-- Execution features: none. Compiler flags: none. RuntimeCapabilities: production.
-- Conformance-only limits: none.

print("testing pcall/xpcall core behavior from pcall.luau")

local function checkresults(expected, ...)
  local t = table.pack(...)
  assert(t.n == #expected, "count: " .. t.n .. " expected " .. #expected)
  for i = 1, t.n do
    assert(t[i] == expected[i], "index " .. i .. ": " .. tostring(t[i]) .. " expected " .. tostring(expected[i]))
  end
end

local function checkerror(...)
  local t = table.pack(...)
  assert(t.n == 2)
  assert(t[1] == false)
  assert(type(t[2]) == "string")
end

local function checkerrorcontains(needle, ...)
  local t = table.pack(...)
  assert(t.n == 2)
  assert(t[1] == false)
  assert(type(t[2]) == "string")
  assert(string.find(t[2], needle, 1, true), t[2])
end

local function checkloggederrorcontains(needle, ...)
  local t = table.pack(...)
  assert(t.n == 4)
  assert(t[1] == "yield")
  assert(t[2] == "return")
  assert(t[3] == false)
  assert(type(t[4]) == "string")
  assert(string.find(t[4], needle, 1, true), t[4])
end

local function colog(f)
  local co = coroutine.create(f)
  local res = {}
  while coroutine.status(co) == "suspended" do
    local run = { coroutine.resume(co) }
    if run[1] then
      table.insert(res, coroutine.status(co) == "suspended" and "yield" or "return")
    else
      table.insert(res, "error")
    end
    table.move(run, 2, #run, 1 + #res, res)
  end
  assert(coroutine.status(co) == "dead")
  return table.unpack(res)
end

-- Basic pcall behavior.
checkresults({ true, 42 }, pcall(function() return 42 end))
checkresults({ true, 1, 2, 42 }, pcall(function(a, b) return a, b, 42 end, 1, 2))
checkresults({ true, 2 }, pcall(function(...) return select("#", ...) end, 1, 2))
checkresults({ true, 42 }, pcall(math.abs, -42))
checkresults({ true, 42 }, pcall(setmetatable({}, {
  __call = function(self, arg)
    return math.abs(arg)
  end,
}), -42))

checkerror(pcall(function() local a = nil / 5 end))
checkerror(pcall(function() select(-100) end))

-- pcall yields and multret.
checkresults({ "yield", "return", true, 42 }, colog(function()
  return pcall(function() coroutine.yield() return 42 end)
end))
checkresults({ "yield", 1, "return", true, 42 }, colog(function()
  return pcall(function() coroutine.yield(1) return 42 end)
end))
checkresults({ "yield", 1, 2, 3, "return", true, 42 }, colog(function()
  return pcall(function() coroutine.yield(1, 2, 3) return 42 end)
end))
checkresults({ "yield", 1, "yield", 2, "yield", 3, "return", true, 42 }, colog(function()
  return pcall(function()
    for i = 1, 3 do
      coroutine.yield(i)
    end
    return 42
  end)
end))
checkresults({ "yield", "return", true, 1, 2, 3 }, colog(function()
  return pcall(function() coroutine.yield() return 1, 2, 3 end)
end))
checkresults({ "yield", 1, "yield", 2, "return", true, true, 3 }, colog(function()
  return pcall(function()
    coroutine.yield(1)
    return pcall(function() coroutine.yield(2) return 3 end)
  end)
end))
checkloggederrorcontains("foo", colog(function()
  return pcall(function() coroutine.yield() error("foo") end)
end))

local res = { pcall(function() return table.unpack(table.create(100, "a")) end) }
assert(#res == 101 and res[1] == true and res[2] == "a" and res[101] == "a")

local co = coroutine.create(function()
  return pcall(function()
    coroutine.yield()
    return table.unpack(table.create(100, "a"))
  end)
end)
assert(coroutine.resume(co) == true)
res = { coroutine.resume(co) }
assert(#res == 102 and res[1] == true and res[2] == true and res[3] == "a" and res[102] == "a")

checkresults({ "yield", 1, 2, 3, "return", true }, colog(function()
  return pcall(coroutine.yield, 1, 2, 3)
end))
checkresults({ "yield", 1, 2, 3, "return", true, true, true }, colog(function()
  return pcall(pcall, pcall, coroutine.yield, 1, 2, 3)
end))
checkresults({ "yield", "return", true, true, true, 42 }, colog(function()
  return pcall(pcall, pcall, function() coroutine.yield() return 42 end)
end))

-- xpcall core behavior.
checkresults({ true, 42 }, xpcall(function() return 42 end, error))
checkresults({ true, 1, 2, 42 }, xpcall(function(a, b) return a, b, 42 end, error, 1, 2))
checkresults({ true, 2 }, xpcall(function(...) return select("#", ...) end, error, 1, 2))
checkresults({ "yield", "return", true, 42 }, colog(function()
  return xpcall(function() coroutine.yield() return 42 end, error)
end))

checkerrorcontains("foo", xpcall(function() error("foo") end, function(err) return err end))
checkresults({ false, "bar" }, xpcall(function() error("foo") end, function(err) return "bar" end))
checkresults({ false, 1 }, xpcall(function() error("foo") end, function(err) return 1, 2 end))
checkresults({ false, "error in error handling" }, xpcall(function() error("foo") end, function(err) error("bar") end))

checkloggederrorcontains("foo", colog(function()
  return xpcall(function() coroutine.yield() error("foo") end, function(err) return err end)
end))
checkresults({ "yield", "return", true, false, "error in error handling" }, colog(function()
  return xpcall(function()
    return xpcall(function() coroutine.yield() error("foo") end, function(err) error("bar") end)
  end, error)
end))
checkresults({ "yield", 42, "return", true, true, true }, colog(function()
  return xpcall(pcall, function(...) return ... end, function()
    return pcall(function() coroutine.yield(42) end)
  end)
end))

checkresults({ false, "missing argument #2 to 'xpcall' (function expected)" }, pcall(xpcall, function() return 42 end))
checkresults(
  { false, "invalid argument #2 to 'xpcall' (function expected, got boolean)" },
  pcall(xpcall, function() return 42 end, true)
)

local function weird()
  coroutine.yield(weird)
  weird()
end

checkerrorcontains("cannot resume dead coroutine", pcall(function()
  for _ in coroutine.wrap(pcall), weird do end
end))

return "OK"
