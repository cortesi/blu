-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
--
-- Ruau-owned conformance script.
-- Source: upstream/conformance/pcall.luau, lines 202-285: pcall/xpcall must
-- close captured locals correctly when protected-call unwinding crosses an error,
-- both immediately and after a coroutine yield. Test bodies are adapted only for
-- standalone helpers and formatting.
--
-- Omitted:
--   * lines 59-67 and 147-200: stack-depth and OOM resource-profile cases.
--   * lines 131-145: `cxxthrow` and `resumeerror` harness helpers.
--
-- Execution features: none. Compiler flags: none. RuntimeCapabilities: production.
-- Conformance-only limits: none.

print("testing pcall/xpcall upvalue closing from pcall.luau")

local function checkresults(expected, ...)
  local t = table.pack(...)
  assert(t.n == #expected, "count: " .. t.n .. " expected " .. #expected)
  for i = 1, t.n do
    assert(t[i] == expected[i], "index " .. i .. ": " .. tostring(t[i]) .. " expected " .. tostring(expected[i]))
  end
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

local upclo

local function uptest(y)
  local a, b, c, d = 1, 2, 3, 4
  upclo = function()
    local t = table.pack("a", "b", "d", "e", "f", "g", "h", "i")
    assert(a == 1)
    assert(b == 2)
    assert(c == 3)
    assert(d == 4)
    a, b, c, d = table.unpack(t)
    return "ok"
  end
  if y then
    y()
  end
  error("oops")
end

-- Immediate unwinding closes locals before the saved closure runs.
do
  upclo = nil
  pcall(uptest, nil)
  assert(upclo() == "ok")
end

do
  upclo = nil
  xpcall(uptest, function(err) end, nil)
  assert(upclo() == "ok")
end

do
  upclo = nil
  xpcall(uptest, function(err) return "e", "e", "e", "e", "e", "e", "e", "e" end, nil)
  assert(upclo() == "ok")
end

-- Deferred unwinding after a yield closes locals before execution resumes.
do
  upclo = nil
  checkresults({ "yield", "return", "ok" }, colog(function()
    pcall(uptest, coroutine.yield)
    return upclo()
  end))
end

do
  upclo = nil
  checkresults({ "yield", "return", "ok" }, colog(function()
    xpcall(uptest, function(err) end, coroutine.yield)
    return upclo()
  end))
end

do
  upclo = nil
  checkresults({ "yield", "return", "ok" }, colog(function()
    xpcall(uptest, function(err) return "e", "e", "e", "e", "e", "e", "e", "e" end, coroutine.yield)
    return upclo()
  end))
end

-- xpcall handlers can observe the closed upvalues too.
do
  local ur
  upclo = nil
  xpcall(uptest, function(err)
    ur = upclo()
  end, nil)
  assert(ur == "ok")
end

do
  local ur
  upclo = nil
  checkresults({ "yield", "return" }, colog(function()
    xpcall(uptest, function(err)
      ur = upclo()
    end, coroutine.yield)
  end))
  assert(ur == "ok")
end

return "OK"
