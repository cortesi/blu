-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
--
-- Ruau-owned conformance script.
-- Source: upstream/conformance/basic.luau, lines 598-797: many arguments
-- and locals, loop upvalue closing, ipairs over array-only storage,
-- mutability-sensitive local chains, import fallback behavior, NaN and
-- negative-zero preservation, and long-string newline handling.
--
-- Omitted:
--   * line 596 uses loadstring and belongs to the explicit runtime-compilation
--     feature gate, not the production-profile conformance set.
--   * later in-scope production slices are covered by sibling `basic_*` owned
--     scripts; remaining fenv, runtime-compilation, resource-profile, and
--     userdata surfaces are explicit compatibility-feature, owned-reduction, or
--     permanent-non-goal rows.
--
-- Execution features: none. Compiler flags: none. RuntimeCapabilities: production.
-- Conformance-only limits: none.

print("testing upvalues, import fallbacks, and literals from basic.luau")

local function concat(head, ...)
  if select("#", ...) == 0 then
    return tostring(head)
  else
    return tostring(head) .. "," .. concat(...)
  end
end

-- many arguments & locals
function f(p1, p2, p3, p4, p5, p6, p7, p8, p9, p10,
    p11, p12, p13, p14, p15, p16, p17, p18, p19, p20,
    p21, p22, p23, p24, p25, p26, p27, p28, p29, p30,
    p31, p32, p33, p34, p35, p36, p37, p38, p39, p40,
    p41, p42, p43, p44, p45, p46, p48, p49, p50, ...)
    local a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14
end

assert(f() == nil)

-- upvalues & loops (validates timely closing)
assert((function()
  local res = {}

  for i = 1, 5 do
    res[#res + 1] = (function() return i end)
  end

  local sum = 0
  for i, f in pairs(res) do sum = sum + f() end

  return sum
end)() == 15)

assert((function()
  local res = {}

  for i in ipairs({ 1, 2, 3, 4, 5 }) do
    res[#res + 1] = (function() return i end)
  end

  local sum = 0
  for i, f in pairs(res) do sum = sum + f() end

  return sum
end)() == 15)

assert((function()
  local res = {}

  local i = 0
  while i <= 5 do
    local j = i
    res[#res + 1] = (function() return j end)
    i = i + 1
  end

  local sum = 0
  for i, f in pairs(res) do sum = sum + f() end

  return sum
end)() == 15)

assert((function()
  local res = {}

  local i = 0
  repeat
    local j = i
    res[#res + 1] = (function() return j end)
    i = i + 1
  until i > 5

  local sum = 0
  for i, f in pairs(res) do sum = sum + f() end

  return sum
end)() == 15)

-- upvalues & loops & break!
assert((function()
  local res = {}

  for i = 1, 10 do
    res[#res + 1] = (function() return i end)
    if i == 5 then
      break
    end
  end

  local sum = 0
  for i, f in pairs(res) do sum = sum + f() end

  return sum
end)() == 15)

assert((function()
  local res = {}

  for i in ipairs({ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 }) do
    res[#res + 1] = (function() return i end)
    if i == 5 then
      break
    end
  end

  local sum = 0
  for i, f in pairs(res) do sum = sum + f() end

  return sum
end)() == 15)

assert((function()
  local res = {}

  local i = 0
  while i < 10 do
    local j = i
    res[#res + 1] = (function() return j end)
    if i == 5 then
      break
    end
    i = i + 1
  end

  local sum = 0
  for i, f in pairs(res) do sum = sum + f() end

  return sum
end)() == 15)

assert((function()
  local res = {}

  local i = 0
  repeat
    local j = i
    res[#res + 1] = (function() return j end)
    if i == 5 then
      break
    end
    i = i + 1
  until i >= 10

  local sum = 0
  for i, f in pairs(res) do sum = sum + f() end

  return sum
end)() == 15)

-- ipairs will not iterate through hash part
assert((function()
  local arr = { [1] = 1, [42] = 42, x = 10 }
  local sum = 0
  for i, v in ipairs(arr) do
    sum = sum + v
  end
  return sum
end)() == 1)

-- the reason why this test is interesting is it ensures we do correct
-- mutability analysis for locals
local function chainTest(n)
  local first = nil
  local last = nil

  -- Build chain of n equality constraints
  for i = 0, n do
    local name = "v" .. i;
    if i == 0 then first = name end
    if i == n then last = name end
  end

  return concat(first, last)
end

assert(chainTest(100) == "v0,v100")

-- this validates import fallbacks
assert(idontexist == nil)
assert(math.idontexist == nil)
assert(pcall(function() return idontexist.a end) == false)
assert(pcall(function() return math.pow.a end) == false)
assert(pcall(function() return math.a.b end) == false)

-- make sure that NaN is preserved by the bytecode compiler
local realnan = tostring(math.abs(0) / math.abs(0))
assert(tostring(0 / 0 * 0) == realnan)
assert(tostring((-1) ^ (1 / 2)) == realnan)

-- make sure that negative zero is preserved by bytecode compiler
assert(tostring(0) == "0")
assert(tostring(-0) == "-0")

-- test newline handling in long strings
assert((function()
  local s1 = [[
]]
  local s2 = [[

]]
  local s3 = [[
foo
bar]]
  local s4 = [[
foo
bar
]]
  return concat(s1, s2, s3, s4)
end)() == ",\n,foo\nbar,foo\nbar\n")

return "OK"
