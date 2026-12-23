-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
--
-- Ruau-owned conformance script.
-- Source: upstream/conformance/basic.luau, lines 285-307 and 326-393:
-- table literals, constructor chunking, duplicate fields, multiple returns,
-- varargs, multret in table literals, table access, and table __index /
-- __newindex behavior.
--
-- Omitted:
--   * lines 308-324 assert exact table traversal order; keep that as a
--     separate keyed-hashing/iteration-order obligation.
--   * lines 395-397 use newproxy/generic userdata, a permanent non-goal.
--   * later in-scope production slices are covered by sibling `basic_*` owned
--     scripts; remaining fenv, runtime-compilation, resource-profile, and
--     userdata surfaces are explicit compatibility-feature, owned-reduction, or
--     permanent-non-goal rows.
--
-- Execution features: none. Compiler flags: none. RuntimeCapabilities: production.
-- Conformance-only limits: none.

print("testing table, multret, and access basics from basic.luau")

local function concat(head, ...)
  if select("#", ...) == 0 then
    return tostring(head)
  else
    return tostring(head) .. "," .. concat(...)
  end
end

-- table literals
assert((function() local t = {} return #t end)() == 0)

assert((function() local t = {1, 2} return #t end)() == 2)
assert((function() local t = {1, 2} return t[1] + t[2] end)() == 3)

assert((function() local t = {data = 4} return t.data end)() == 4)
assert((function() local t = {[1 + 2] = 4} return t[3] end)() == 4)

assert((function() local t = {data = 4, [1 + 2] = 5} return t.data + t[3] end)() == 9)
assert((function() local t = {[1] = 1, [2] = 2} return t[1] + t[2] end)() == 3)

-- table constructor chunk boundaries
assert((function() return table.concat({}, ",") end)() == "")
assert((function() return table.concat({1}, ",") end)() == "1")
assert((function() return table.concat({1, 2}, ",") end)() == "1,2")
assert((function()
  return table.concat({1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15}, ",")
end)() == "1,2,3,4,5,6,7,8,9,10,11,12,13,14,15")
assert((function()
  return table.concat({1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16}, ",")
end)() == "1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16")
assert((function()
  return table.concat({1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17}, ",")
end)() == "1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17")

-- table literals may contain duplicate fields; Luau assigns them left to right.
assert((function() local t = {data = 4, data = nil, data = 42} return t.data end)() == 42)
assert((function() local t = {data = 4, data = nil, data = 42, data = nil} return t.data end)() == nil)

-- multiple returns
assert((function() function foo() return 2, 3, 4 end local a, b, c = foo() return "" .. a .. b .. c end)() == "234")
assert((function() function foo() return 2, 3, 4 end local a, b, c = 1, foo() return "" .. a .. b .. c end)() == "123")
assert((function() function foo() return 2 end local a, b, c = 1, foo() return "" .. a .. b .. tostring(c) end)() == "12nil")

assert((function() function foo() return 2, 3 end a, b, c, d = 1, foo() return "" .. a .. b .. c .. tostring(d) end)() == "123nil")
assert((function()
  function foo()
    return 2, 3
  end
  local a, b, c, d
  a, b, c, d = 1, foo()
  return "" .. a .. b .. c .. tostring(d)
end)() == "123nil")

-- varargs
assert((function() function foo(...) local a, b, c = ... return a + b + c end return foo(1, 2, 3) end)() == 6)
assert((function() function foo(x, ...) local a, b, c = ... return a + b + c end return foo(1, 2, 3, 4) end)() == 9)

assert((function() function foo(...) a, b, c = ... return a + b + c end return foo(1, 2, 3) end)() == 6)
assert((function() function foo(x, ...) a, b, c = ... return a + b + c end return foo(1, 2, 3, 4) end)() == 9)

assert((function()
  function foo(...)
    local a, b, c = ...
    return tostring(a) .. tostring(b) .. tostring(c)
  end
  return foo(1, 2)
end)() == "12nil")

-- varargs + multiple returns
assert((function() function foo(...) return ... end return concat(foo(1, 2, 3)) end)() == "1,2,3")
assert((function() function foo(...) return ... end return foo() end)() == nil)
assert((function() function foo(a, ...) return a + 10, ... end return concat(foo(1, 2, 3)) end)() == "11,2,3")

assert((function() function foo(...) return ... end function bar(...) return foo(...) end return concat(bar(1, 2, 3)) end)() == "1,2,3")
assert((function() function foo(...) return ... end function bar(...) return foo(...) end return bar() end)() == nil)
assert((function()
  function foo(a, ...)
    return a + 10, ...
  end
  function bar(a, ...)
    return foo(a * 2, ...)
  end
  return concat(bar(1, 2, 3))
end)() == "12,2,3")

assert((function()
  function pack(first, ...)
    if not first then
      return {}
    end

    local t = pack(...)
    table.insert(t, 1, first)
    return t
  end
  function foo(...)
    return pack(...)
  end
  return #foo(0, 1, 2)
end)() == 3)

-- multret + table literals
assert((function() function foo(...) return { ... } end return #(foo()) end)() == 0)
assert((function() function foo(...) return { ... } end return #(foo(1, 2, 3)) end)() == 3)
assert((function() function foo() return 1, 2, 3 end return #({foo()}) end)() == 3)

assert((function() function foo() return 1, 2, 3 end return table.concat({foo()}, ",") end)() == "1,2,3")
assert((function()
  function foo()
    return 1, 2, 3
  end
  return table.concat({1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, foo()}, ",")
end)() == "1,2,3,4,5,6,7,8,9,10,11,12,13,14,1,2,3")
assert((function()
  function foo()
    return 1, 2, 3
  end
  return table.concat({1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, foo()}, ",")
end)() == "1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,1,2,3")
assert((function()
  function foo()
    return 1, 2, 3
  end
  return table.concat({1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, foo()}, ",")
end)() == "1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,1,2,3")
assert((function()
  function foo()
    return 1, 2, 3
  end
  return table.concat({1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, foo()}, ",")
end)() == "1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,1,2,3")

-- table access
assert((function() local t = {6, 9, 7} return t[2] end)() == 9)
assert((function() local t = {6, 9, 7} return t[0] end)() == nil)
assert((function() local t = {6, 9, 7} return t[4] end)() == nil)
assert((function() local t = {6, 9, 7} return t[4.5] end)() == nil)
assert((function() local t = {6, 9, 7, [4.5] = 11} return t[4.5] end)() == 11)
assert((function() local t = {6, 9, 7, a = 11} return t["a"] end)() == 11)
assert((function()
  local t = {6, 9, 7}
  setmetatable(t, { __index = function(t, i) return i * 10 end })
  return concat(t[2], t[5])
end)() == "9,50")

assert((function() local t = {6, 9, 7} t[2] = 10 return t[2] end)() == 10)
assert((function() local t = {6, 9, 7} t[0] = 5 return t[0] end)() == 5)
assert((function() local t = {6, 9, 7} t[4] = 10 return t[4] end)() == 10)
assert((function() local t = {6, 9, 7} t[4.5] = 10 return t[4.5] end)() == 10)
assert((function() local t = {6, 9, 7} t["a"] = 11 return t["a"] end)() == 11)
assert((function()
  local t = {6, 9, 7}
  setmetatable(t, { __newindex = function(t, i, v) rawset(t, i * 10, v) end })
  t[1] = 17
  t[5] = 1
  return concat(t[1], t[5], t[50])
end)() == "17,nil,1")

return "OK"
