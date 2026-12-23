-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
--
-- Ruau-owned conformance script.
-- Source: upstream/conformance/basic.luau, lines 161-248 and 252-283:
-- table __len metamethods, while/repeat control flow, numeric for edge cases,
-- generic for over ipairs/pairs/next, custom iterators, and multret in
-- iterator context.
--
-- Omitted:
--   * line 160 uses newproxy/generic userdata, a permanent non-goal.
--   * lines 249-250 assert exact mixed array/hash traversal order; keep that
--     as a separate keyed-hashing/iteration-order obligation.
--   * later production slices are covered by sibling `basic_*` owned scripts;
--     remaining fenv, runtime-compilation, and userdata surfaces are explicit
--     compatibility-feature or permanent-non-goal rows.
--
-- Execution features: none. Compiler flags: none. RuntimeCapabilities: production.
-- Conformance-only limits: none.

print("testing control flow and iterator basics from basic.luau")

local function concat(head, ...)
  if select("#", ...) == 0 then
    return tostring(head)
  else
    return tostring(head) .. "," .. concat(...)
  end
end

-- __len metamethod
assert((function()
  local t = {}
  setmetatable(t, { __len = function() return 42 end })
  return #t
end)() == 42)

-- while/repeat
assert((function() local a = 10 local b = 1 while a > 1 do b = b * 2 a = a - 1 end return b end)() == 512)
assert((function() local a = 10 local b = 1 repeat b = b * 2 a = a - 1 until a == 1 return b end)() == 512)

assert((function() local a = 10 local b = 1 while true do b = b * 2 a = a - 1 if a == 1 then break end end return b end)() == 512)
assert((function() local a = 10 local b = 1 while true do b = b * 2 a = a - 1 if a == 1 then break else end end return b end)() == 512)
assert((function() local a = 10 local b = 1 repeat b = b * 2 a = a - 1 if a == 1 then break end until false return b end)() == 512)
assert((function() local a = 10 local b = 1 repeat b = b * 2 a = a - 1 if a == 1 then break else end until false return b end)() == 512)

assert((function() repeat local a = 5 until a - 4 < 0 or a - 4 >= 0 end)() == nil)

-- numeric for
assert((function() local a = 1 for b = 1, 9 do a = a * 2 end return a end)() == 512)
assert((function() local a = 1 for b = 1, 9, 2 do a = a * 2 end return a end)() == 32)
assert((function() local a = 1 for b = 1, 9, -2 do a = a * 2 end return a end)() == 1)
assert((function() local a = 1 for b = 9, 1, -2 do a = a * 2 end return a end)() == 32)

assert((function() local a = 1 for b = 1, 9 do a = a * 2 if a == 128 then break end end return a end)() == 128)
assert((function() local a = 1 for b = 1, 9 do a = a * 2 if a == 128 then break else end end return a end)() == 128)

assert((function() local a = 1 for b = 9, 1, -2 do a = a * 2 b = nil end return a end)() == 32)

local zero = tonumber("0")
assert((function() local c = 0 for i = 1, 10, 0 do c += 1 if c > 10 then break end end return c end)() == 0)
assert((function() local c = 0 for i = 10, 1, 0 do c += 1 if c > 10 then break end end return c end)() == 11)
assert((function() local c = 0 for i = 1, 10, zero do c += 1 if c > 10 then break end end return c end)() == 0)
assert((function() local c = 0 for i = 10, 1, zero do c += 1 if c > 10 then break end end return c end)() == 11)

local nan = tonumber("nan")
assert((function() local c = 0 for i = 1, 0 / 0 do c += 1 end return c end)() == 0)
assert((function() local c = 0 for i = 1, 0 / 0, -1 do c += 1 end return c end)() == 0)
assert((function() local c = 0 for i = 1, nan do c += 1 end return c end)() == 0)
assert((function() local c = 0 for i = 1, nan, -1 do c += 1 end return c end)() == 0)

assert((function() local c = 0 for i = 1, 10, 0 / 0 do c += 1 end return c end)() == 0)
assert((function() local c = 0 for i = 10, 1, 0 / 0 do c += 1 end return c end)() == 1)
assert((function() local c = 0 for i = 1, 10, nan do c += 1 end return c end)() == 0)
assert((function() local c = 0 for i = 10, 1, nan do c += 1 end return c end)() == 1)

assert((function() local c = 0 for i = -math.huge, 0, math.huge do c += 1 end return c end)() == 1)
assert((function() local c = 0 for i = math.huge, math.huge, -math.huge do c += 1 end return c end)() == 1)

-- generic for: ipairs
assert((function() local a = "" for k in ipairs({5, 6, 7}) do a = a .. k end return a end)() == "123")
assert((function() local a = "" for k, v in ipairs({5, 6, 7}) do a = a .. k end return a end)() == "123")
assert((function() local a = "" for k, v in ipairs({5, 6, 7}) do a = a .. v end return a end)() == "567")

assert((function() local a = "" for k in ipairs({5, 6, 7, nil, 8}) do a = a .. k end return a end)() == "123")
assert((function() local a = "" for k, v in ipairs({5, 6, 7, nil, 8}) do a = a .. k end return a end)() == "123")
assert((function() local a = "" for k, v in ipairs({5, 6, 7, nil, 8}) do a = a .. v end return a end)() == "567")

local inext = ipairs({5, 6, 7})
assert(concat(inext({5, 6, 7}, 2)) == "3,7")

-- generic for: pairs and next
assert((function() local a = "" for k in pairs({5, 6, 7}) do a = a .. k end return a end)() == "123")
assert((function() local a = "" for k, v in pairs({5, 6, 7}) do a = a .. k end return a end)() == "123")
assert((function() local a = "" for k, v in pairs({5, 6, 7}) do a = a .. v end return a end)() == "567")

assert((function() local a = "" for k in pairs({5, 6, 7, nil, 8}) do a = a .. k end return a end)() == "1235")
assert((function() local a = "" for k, v in pairs({5, 6, 7, nil, 8}) do a = a .. k end return a end)() == "1235")
assert((function() local a = "" for k, v in pairs({5, 6, 7, nil, 8}) do a = a .. v end return a end)() == "5678")

assert((function() local a = {} for k in pairs({a = 1, b = 2, c = 3}) do a[k] = 1 end return a.a + a.b + a.c end)() == 3)
assert((function() local a = {} for k, v in pairs({a = 1, b = 2, c = 3}) do a[k] = 1 end return a.a + a.b + a.c end)() == 3)
assert((function() local a = {} for k, v in pairs({a = 1, b = 2, c = 3}) do a[k] = v end return a.a + a.b + a.c end)() == 6)

assert((function() local a = "" for k in next, {5, 6, 7} do a = a .. k end return a end)() == "123")
assert((function() local a = "" for k, v in next, {5, 6, 7} do a = a .. k end return a end)() == "123")
assert((function() local a = "" for k, v in next, {5, 6, 7} do a = a .. v end return a end)() == "567")
assert((function() local a = {} for k in next, {a = 1, b = 2, c = 3} do a[k] = 1 end return a.a + a.b + a.c end)() == 3)
assert((function() local a = {} for k, v in next, {a = 1, b = 2, c = 3} do a[k] = 1 end return a.a + a.b + a.c end)() == 3)
assert((function() local a = {} for k, v in next, {a = 1, b = 2, c = 3} do a[k] = v end return a.a + a.b + a.c end)() == 6)

assert((function() local a = "" for k, v, p in pairs({a = 1, b = 2, c = 3}) do a = a .. tostring(p) end return a end)() == "nilnilnil")

assert((function() local a = 1 for _ in pairs({1, 2, 3}) do a = a * 2 if a == 4 then break end end return a end)() == 4)
assert((function() local a = 1 for _ in pairs({1, 2, 3}) do a = a * 2 if a == 4 then break else end end return a end)() == 4)
assert((function() local a = 1 for b in pairs({1, 2, 3}) do a = a * 2 b = nil end return a end)() == 8)

local function list_iter(t)
  local i = 0
  local n = table.getn(t)
  return function()
    i = i + 1
    if i <= n then
      return t[i]
    end
  end
end

assert((function() local a = "" for e in list_iter({4, 2, 1}) do a = a .. e end return a end)() == "421")

assert((function()
  local function f()
    return {5, 6, 7}, 8, 9, 0
  end

  local a = ""
  for k, v in ipairs(f()) do
    a = a .. v
  end
  return a
end)() == "567")

return "OK"
