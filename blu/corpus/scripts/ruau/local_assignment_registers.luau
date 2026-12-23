-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
--
-- Ruau-owned conformance script.
-- Source: Ruau original. A table constructor writes its register and then
-- fills its items through the registers above it, and a call puts its
-- function in its register and its arguments and the callee frame above it.
-- An assignment to an existing local built a table or a call value in a
-- temporary register, but an if-expression passed the register of the local
-- to its branches, and a table or a call in a branch was built there. The
-- items and the call frame then replaced the locals above the target, and
-- an item or an argument that read the target read the new table or the
-- function. After `local listed = #v > 0`, `v = if entry then { entry }
-- else {}` replaced `listed` with `entry`. The cases cover tables, calls,
-- method calls, and `and` and `or` values in if-expression branches; nested
-- if-expressions; locals with a comparison, `not`, or `#` value above the
-- target; values that read the target; `if`, `while`, `repeat`, numeric
-- `for`, and generic `for` blocks; multiple assignment; compound
-- assignment; inlined calls; and a negative number constant.
--
-- Omitted: nothing. The script has no upstream counterpart.
--
-- Execution features: none. Compiler flags: none. RuntimeCapabilities: production.
-- Conformance-only limits: none.

print("testing values assigned to existing locals")

local function pair(a, b)
  return { a, b }
end

local function id(value)
  return value
end

local function count(...)
  return select("#", ...)
end

-- Calls through `lib` read their function from a table field.
local lib = { pair = pair, id = id }

-- `obj:get(value)` returns the value with a tag.
local obj = {
  tag = "o",
  get = function(self, value)
    return self.tag .. tostring(value)
  end,
}

-- the reported case
do
  local function listed_after(entry: { name: string }?): any
    local v: { any } = {}
    local listed = #v > 0
    if not listed then
      v = if entry then { entry } else {}
    end
    return listed
  end
  assert(listed_after({ name = "X" }) == false)
  assert(listed_after(nil) == false)

  local function value_after(entry: { name: string }?): any
    local v: { any } = {}
    local listed = #v > 0
    if not listed then
      v = if entry then { entry } else {}
    end
    return v
  end
  local entry = { name = "X" }
  local v = value_after(entry)
  assert(#v == 1 and v[1] == entry)
  assert(#value_after(nil) == 0)
end

-- a table in a branch, with a comparison, `not`, or `#` local above the target
do
  local function run(flag, item)
    local v = {}
    local compared = #v > 0
    local negated = not flag
    local length = #v
    v = if flag then { item } else {}
    return v, compared, negated, length
  end
  local v, compared, negated, length = run(true, "a")
  assert(#v == 1 and v[1] == "a")
  assert(compared == false and negated == false and length == 0)
  v, compared, negated, length = run(false, "a")
  assert(#v == 0 and compared == false and negated == true and length == 0)
end

-- tables with many items, keyed items, records, and multret tails
do
  local function run(flag, a, b, ...)
    local v = nil
    local kept = not flag
    local also = a
    v = if flag then { a, b, a, b } else nil
    local w = nil
    local w_kept = #b
    w = if flag then { [a] = b, b } else nil
    local r = nil
    local r_kept = a == b
    r = if flag then { name = a, value = b } else nil
    local t = nil
    local t_kept = also
    t = if flag then { a, ... } else nil
    local u = nil
    local u_kept = also
    u = if flag then { a, pair(b, a) } else nil
    return v, kept, also, w, w_kept, r, r_kept, t, t_kept, u, u_kept
  end
  local v, kept, also, w, w_kept, r, r_kept, t, t_kept, u, u_kept = run(true, "a", "bb", 1, 2)
  assert(#v == 4 and v[1] == "a" and v[4] == "bb")
  assert(kept == false and also == "a")
  assert(w.a == "bb" and w[1] == "bb" and w_kept == 2)
  assert(r.name == "a" and r.value == "bb" and r_kept == false)
  assert(#t == 3 and t[1] == "a" and t[2] == 1 and t[3] == 2 and t_kept == "a")
  assert(#u == 2 and u[1] == "a" and u[2][1] == "bb" and u[2][2] == "a" and u_kept == "a")
end

-- values that read the target
do
  local function run(flag)
    local v = { "old" }
    local kept = #v
    v = if flag then { v, v[1] } else {}
    return v, kept
  end
  local v, kept = run(true)
  assert(#v == 2 and v[1][1] == "old" and v[2] == "old" and kept == 1)

  local function call(flag, x)
    local kept = not flag
    x = if flag then id(x) else nil
    local y = x
    y = if flag then lib.pair(y, y) else nil
    return x, y, kept
  end
  local x, y, kept_call = call(true, 5)
  assert(x == 5 and y[1] == 5 and y[2] == 5 and kept_call == false)
end

-- calls, method calls, and calls without arguments in a branch
do
  local function zero()
    return "z"
  end
  local function run(flag, value)
    local x = nil
    local compared = value == 1
    local negated = not value
    x = if flag then pair(value, compared) else nil
    local m = nil
    local m_kept = #tostring(value)
    m = if flag then obj:get(value) else nil
    local z = nil
    local z_kept = compared
    z = if flag then zero() else nil
    local s = nil
    local s_kept = negated
    s = if flag then lib.id(count(value, value)) else nil
    return x, compared, negated, m, m_kept, z, z_kept, s, s_kept
  end
  local x, compared, negated, m, m_kept, z, z_kept, s, s_kept = run(true, 1)
  assert(x[1] == 1 and x[2] == true and compared == true and negated == false)
  assert(m == "o1" and m_kept == 1)
  assert(z == "z" and z_kept == true)
  assert(s == 2 and s_kept == false)
end

-- `and` and `or` values with tables and calls
do
  local function run(flag, value)
    local x = nil
    local length = #value
    x = flag and { value }
    local y = nil
    local compared = length > 1
    y = flag or pair(value, length)
    local z = nil
    local negated = not flag
    z = (flag and { value }) or pair(value, value)
    return x, length, y, compared, z, negated
  end
  local x, length, y, compared, z, negated = run(false, "ab")
  assert(x == false and length == 2)
  assert(y[1] == "ab" and y[2] == 2 and compared == true)
  assert(z[1] == "ab" and z[2] == "ab" and negated == true)
end

-- nested if-expressions
do
  local function run(a, b, item)
    local v = {}
    local length = #v
    local negated = not a
    v = if a then (if b then { item } else { item, item }) else {}
    local w = nil
    local compared = length < 1
    w = if a then (if b then pair(item, b) else nil) else (if b then { b } else nil)
    return v, length, negated, w, compared
  end
  local v, length, negated, w, compared = run(true, false, "i")
  assert(#v == 2 and v[2] == "i" and length == 0 and negated == false)
  assert(w == nil and compared == true)
  v, length, negated, w, compared = run(true, true, "i")
  assert(#v == 1 and v[1] == "i" and w[1] == "i" and w[2] == true)
  v, length, negated, w, compared = run(false, true, "i")
  assert(#v == 0 and negated == true and w[1] == true and compared == true)
end

-- `while`, `repeat`, numeric `for`, and generic `for` blocks
do
  local function run(items)
    local v = {}
    local length = #items
    local negated = not items
    local steps = 0
    while steps < 2 do
      v = if length > 0 then { steps } else {}
      steps += 1
    end
    assert(v[1] == 1 and length == 3 and negated == false)
    repeat
      v = if length > 0 then pair(steps, length) else {}
      steps += 1
    until steps > 3
    assert(v[1] == 3 and v[2] == 3 and length == 3 and negated == false)
    for index = 1, 2 do
      v = if index > 0 then { index } else v
    end
    assert(v[1] == 2 and length == 3 and negated == false)
    for _, item in items do
      v = if item then { item } else v
    end
    assert(v[1] == "c" and length == 3 and negated == false)
    for index = 1, 2 do
      index = if index > 1 then id(index * 10) else index
      v = { index }
    end
    assert(v[1] == 20 and length == 3)
    return v
  end
  run({ "a", "b", "c" })
end

-- multiple assignment
do
  local function run(flag, value)
    local x, y = 1, 2
    local length = #value
    x, y = if flag then { value } else {}, y
    assert(#x == 1 and x[1] == value and y == 2 and length == 1)
    local p, q = nil, nil
    local negated = not flag
    p, q = if flag then pair(value, length) else nil, if flag then { length } else length
    assert(p[1] == value and p[2] == 1 and q[1] == 1 and negated == false)
    return true
  end
  assert(run(true, "a"))
end

-- compound assignment
do
  local function run(flag)
    local x = 1
    local negated = not flag
    x += if flag then id(2) else 3
    local s = "s"
    local length = #s
    s ..= if flag then lib.id("t") else "u"
    return x, negated, s, length
  end
  local x, negated, s, length = run(true)
  assert(x == 3 and negated == false and s == "st" and length == 1)
end

-- inlined calls
do
  local function double(value)
    return value * 2
  end
  local function wrap(value)
    return { value }
  end
  local function run(flag, value)
    local x = 0
    local negated = not flag
    x = if flag then double(value) else 0
    local w: any = value
    local length = #tostring(value)
    w = if flag then wrap(w) else nil
    return x, negated, w, length
  end
  local x, negated, w, length = run(true, 4)
  assert(x == 8 and negated == false and w[1] == 4 and length == 1)

  -- An inlined body that reads the target through an upvalue. Upstream Luau
  -- at optimization level 2 builds this table in the register of `x`, so the
  -- item reads the new table.
  local function captured(flag)
    local x: any = 1
    local n = 2
    local function wrap_x()
      return { x }
    end
    x = if flag then wrap_x() else nil
    local y: any = 3
    local function wrap_y()
      return { y }
    end
    y = wrap_y()
    return x[1], n, y[1]
  end
  local first, kept, second = captured(true)
  assert(first == 1 and kept == 2 and second == 3)
end

-- a negative number constant
do
  local function run(flag)
    local a = 0
    local b = 5
    a = if flag then -1 else 2
    local c = 0
    local d = 6
    c = -2
    return a, b, c, d
  end
  local a, b, c, d = run(true)
  assert(a == -1 and b == 5 and c == -2 and d == 6)
end

-- a local that a closure captures
do
  local function run(flag, value)
    local x = nil
    local negated = not flag
    local function get()
      return x
    end
    x = if flag then { value } else pair(value, value)
    return get(), negated
  end
  local x, negated = run(true, "v")
  assert(x[1] == "v" and negated == false)
  x, negated = run(false, "v")
  assert(x[1] == "v" and x[2] == "v" and negated == true)
end

return "OK"
