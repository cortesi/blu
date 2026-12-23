-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
--
-- Ruau-owned conformance script.
-- Source: upstream/conformance/basic.luau, lines 523-593: rawequal,
-- rawequal pcall fallback behavior, arithmetic metatable operations, string
-- comparison ordering, array access, and array __index / __newindex behavior.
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

print("testing rawequal, metatable ops, and array access from basic.luau")

local function concat(head, ...)
  if select("#", ...) == 0 then
    return tostring(head)
  else
    return tostring(head) .. "," .. concat(...)
  end
end

-- rawequal
assert(rawequal(true, 5) == false)
assert(rawequal(nil, nil) == true)
assert(rawequal(true, false) == false)
assert(rawequal(true, true) == true)
assert(rawequal(0, -0) == true)
assert(rawequal(1, 2) == false)
assert(rawequal("a", "a") == true)
assert(rawequal("a", "b") == false)
assert((function()
  a = {}
  b = {}
  mt = { __eq = function(l, r) return #l == #r end }
  setmetatable(a, mt)
  setmetatable(b, mt)
  return concat(a == b, rawequal(a, b))
end)() == "true,false")

-- rawequal fallback
assert(concat(pcall(rawequal, "a", "a")) == "true,true")
assert(concat(pcall(rawequal, "a", "b")) == "true,false")
assert(concat(pcall(rawequal, "a", nil)) == "true,false")
assert(pcall(rawequal, "a") == false)

-- metatable ops
local function vec3t(x, y, z)
  return setmetatable({ x = x, y = y, z = z }, {
    __add = function(l, r)
      return vec3t(l.x + r.x, l.y + r.y, l.z + r.z)
    end,
    __sub = function(l, r)
      return vec3t(l.x - r.x, l.y - r.y, l.z - r.z)
    end,
    __mul = function(l, r)
      if type(r) == "number" then
        return vec3t(l.x * r, l.y * r, l.z * r)
      else
        return vec3t(l.x * r.x, l.y * r.y, l.z * r.z)
      end
    end,
    __div = function(l, r)
      if type(r) == "number" then
        return vec3t(l.x / r, l.y / r, l.z / r)
      else
        return vec3t(l.x / r.x, l.y / r.y, l.z / r.z)
      end
    end,
    __idiv = function(l, r)
      if type(r) == "number" then
        return vec3t(l.x // r, l.y // r, l.z // r)
      else
        return vec3t(l.x // r.x, l.y // r.y, l.z // r.z)
      end
    end,
    __unm = function(v)
      return vec3t(-v.x, -v.y, -v.z)
    end,
    __tostring = function(v)
      return string.format("%g, %g, %g", v.x, v.y, v.z)
    end,
  })
end

assert((function() return tostring(vec3t(1, 2, 3) + vec3t(4, 5, 6)) end)() == "5, 7, 9")
assert((function() return tostring(vec3t(1, 2, 3) - vec3t(4, 5, 6)) end)() == "-3, -3, -3")
assert((function() return tostring(vec3t(1, 2, 3) * vec3t(4, 5, 6)) end)() == "4, 10, 18")
assert((function() return tostring(vec3t(1, 2, 3) / vec3t(2, 4, 8)) end)() == "0.5, 0.5, 0.375")
assert((function() return tostring(vec3t(1, 2, 3) // vec3t(2, 4, 2)) end)() == "0, 0, 1")
assert((function() return tostring(vec3t(1, 2, 3) // vec3t(-2, -4, -2)) end)() == "-1, -1, -2")

assert((function() return tostring(vec3t(1, 2, 3) * 2) end)() == "2, 4, 6")
assert((function() return tostring(vec3t(1, 2, 3) / 2) end)() == "0.5, 1, 1.5")
assert((function() return tostring(vec3t(1, 2, 3) // 2) end)() == "0, 1, 1")
assert((function() return tostring(-vec3t(1, 2, 3)) end)() == "-1, -2, -3")

-- string comparison
local function cmp(a, b)
  return a < b, a <= b, a > b, a >= b
end

assert(concat(cmp("a", "b")) == "true,true,false,false")
assert(concat(cmp("a", "a")) == "false,true,false,true")
assert(concat(cmp("a", "")) == "false,false,true,true")
assert(concat(cmp("", "\0")) == "true,true,false,false")
assert(concat(cmp("abc", "abd")) == "true,true,false,false")
assert(concat(cmp("ab\0c", "ab\0d")) == "true,true,false,false")
assert(concat(cmp("ab\0c", "ab\0")) == "false,false,true,true")
assert(concat(cmp("\0a", "\0b")) == "true,true,false,false")
assert(concat(cmp("a", "a\0")) == "true,true,false,false")
assert(concat(cmp("a", "\200")) == "true,true,false,false")

-- array access
assert((function() local a = {4, 5, 6} return a[3] end)() == 6)
assert((function() local a = {4, 5, nil, 6} return a[3] end)() == nil)
assert((function()
  local a = {4, 5, nil, 6}
  setmetatable(a, { __index = function() return 42 end })
  return a[4]
end)() == 6)
assert((function()
  local a = {4, 5, nil, 6}
  setmetatable(a, { __index = function() return 42 end })
  return a[3]
end)() == 42)
assert((function() local a = {4, 5, 6} a[3] = 8 return a[3] end)() == 8)
assert((function() local a = {4, 5, nil, 6} a[3] = 8 return a[3] end)() == 8)
assert((function()
  local a = {4, 5, nil, 6}
  setmetatable(a, { __newindex = function(t, i) rawset(t, i, 42) end })
  a[4] = 0
  return a[4]
end)() == 0)
assert((function()
  local a = {4, 5, nil, 6}
  setmetatable(a, { __newindex = function(t, i) rawset(t, i, 42) end })
  a[3] = 0
  return a[3]
end)() == 42)

assert((function()
  local a = {4, 5, nil, 6}
  return concat(a[1], a[3], a[4], a[100])
end)() == "4,nil,6,nil")
assert((function()
  local a = {4, 5, nil, 6}
  a[1] = 42
  a[3] = 0
  a[100] = 75
  return concat(a[1], a[3], a[75], a[100])
end)() == "42,0,nil,75")

return "OK"
