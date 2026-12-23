-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
--
-- Ruau-owned conformance script.
-- Source: upstream/conformance/basic.luau, lines 399-454 and 471-518:
-- boolean short-circuit behavior, table-backed method/namecall fast paths,
-- array lookup with metatable fallback, and table equality / __eq behavior.
--
-- Omitted:
--   * lines 456-469 use newproxy/generic userdata namecall, a permanent
--     non-goal.
--   * lines 519-521 use newproxy/generic userdata equality, a permanent
--     non-goal.
--   * later in-scope production slices are covered by sibling `basic_*` owned
--     scripts; remaining fenv, runtime-compilation, resource-profile, and
--     userdata surfaces are explicit compatibility-feature, owned-reduction, or
--     permanent-non-goal rows.
--
-- Execution features: none. Compiler flags: none. RuntimeCapabilities: production.
-- Conformance-only limits: none.

print("testing logical operators, namecall, and comparison from basic.luau")

local function concat(head, ...)
  if select("#", ...) == 0 then
    return tostring(head)
  else
    return tostring(head) .. "," .. concat(...)
  end
end

-- and/or
assert((function() local a = 1 a = a and 2 return a end)() == 2)
assert((function() local a = nil a = a and 2 return a end)() == nil)
assert((function() local a = 1 a = a or 2 return a end)() == 1)
assert((function() local a = nil a = a or 2 return a end)() == 2)

assert((function() local a = 1 local b = 2 a = a and b return a end)() == 2)
assert((function() local a = nil local b = 2 a = a and b return a end)() == nil)
assert((function() local a = 1 local b = 2 a = a or b return a end)() == 1)
assert((function() local a = nil local b = 2 a = a or b return a end)() == 2)

assert((function() local a = 1 b = 2 a = a and b return a end)() == 2)
assert((function() local a = nil b = 2 a = a and b return a end)() == nil)
assert((function() local a = 1 b = 2 a = a or b return a end)() == 1)
assert((function() local a = nil b = 2 a = a or b return a end)() == 2)

-- table access: method calls + fake oop via metatable
assert((function()
  local Class = {}
  Class.__index = Class

  function Class.new()
    local self = {}
    setmetatable(self, Class)
    self.field = 5
    return self
  end

  function Class:GetField()
    return self.field
  end

  local object = Class.new()
  return object:GetField()
end)() == 5)

-- table access: evil indexer
assert((function()
  local a = {5}
  local b = {6}
  local mt = { __index = function() return b[1] end }
  setmetatable(a, mt)
  b = a.hi
  return b
end)() == 6)

-- table access: fast-path tests for array lookup
assert((function() local a = {9, [1.5] = 7} return a[1], a[2], a[1.5] end)() == 9, nil, 7)
assert((function()
  local a = {9, [1.5] = 7}
  setmetatable(a, { __index = function() return 5 end })
  return concat(a[1], a[2], a[1.5])
end)() == "9,5,7")
assert((function()
  local a = {9, nil, 11}
  setmetatable(a, { __index = function() return 5 end })
  return concat(a[1], a[2], a[3], a[4])
end)() == "9,5,11,5")

-- namecall for oop to test fast paths
assert((function()
  local Class = {}
  Class.__index = Class

  function Class:new(klass, v)
    local self = { value = v }
    setmetatable(self, Class)
    return self
  end

  function Class:get()
    return self.value
  end

  function Class:set(v)
    self.value = v
  end

  local n = Class:new(32)
  n:set(42)
  return n:get()
end)() == 42)

-- comparison: basic types
assert((function() a = nil return concat(a == nil, a ~= nil) end)() == "true,false")
assert((function() a = nil return concat(a == 1, a ~= 1) end)() == "false,true")
assert((function() a = 1 return concat(a == 1, a ~= 1) end)() == "true,false")
assert((function() a = 1 return concat(a == 2, a ~= 2) end)() == "false,true")
assert((function() a = true return concat(a == true, a ~= true) end)() == "true,false")
assert((function() a = true return concat(a == false, a ~= false) end)() == "false,true")
assert((function() a = "a" return concat(a == "a", a ~= "a") end)() == "true,false")
assert((function() a = "a" return concat(a == "b", a ~= "b") end)() == "false,true")

-- comparison: tables
assert((function() a = {} return concat(a == a, a ~= a) end)() == "true,false")
assert((function() a = {} b = {} return concat(a == b, a ~= b) end)() == "false,true")

assert((function() a = {} setmetatable(a, {}) return concat(a == a, a ~= a) end)() == "true,false")
assert((function()
  a = {}
  b = {}
  mt = {}
  setmetatable(a, mt)
  setmetatable(b, mt)
  return concat(a == b, a ~= b)
end)() == "false,true")

assert((function()
  a = {}
  b = {}
  mt = { __eq = function(l, r) return #l == #r end }
  setmetatable(a, mt)
  setmetatable(b, mt)
  return concat(a == b, a ~= b)
end)() == "true,false")
assert((function()
  a = {}
  b = {}
  function eq(l, r)
    return #l == #r
  end
  setmetatable(a, { __eq = eq })
  setmetatable(b, { __eq = eq })
  return concat(a == b, a ~= b)
end)() == "true,false")
assert((function()
  a = {}
  b = {}
  setmetatable(a, { __eq = function(l, r) return #l == #r end })
  setmetatable(b, { __eq = function(l, r) return #l == #r end })
  return concat(a == b, a ~= b)
end)() == "false,true")

return "OK"
