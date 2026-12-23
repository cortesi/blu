-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
--
-- Ruau-owned conformance script.
-- Source: Ruau original. A local statement declares its locals before it
-- compiles their values. A short-circuit `and` or `or` value whose target
-- register belonged to one of those locals took a scratch register below the
-- target, which could hold the function of the call or an earlier value of
-- the list. `local list, fits = add(target and target.ids, "a")` failed with
-- "attempt to call a table value", and `local a, b = x, y and y.f` replaced
-- `a`. The cases cover call arguments, method calls, multiple results,
-- assignments, returns, table constructors, local value lists, and inlined
-- bodies.
--
-- Omitted: nothing. The script has no upstream counterpart.
--
-- Execution features: none. Compiler flags: none. RuntimeCapabilities: production.
-- Conformance-only limits: none.

print("testing short-circuit values in call arguments and local lists")

local function add(list: { string }?, value: string): ({ string }, boolean)
  local out = list or {}
  table.insert(out, value)
  return out, true
end

local function three(a, b, c)
  return a, b, c
end

-- Calls through `lib` read their function from a table field.
local lib = { add = add, three = three }

local target: { ids: { string }?, name: string? }? = { ids = {}, name = "t" }
local missing: { ids: { string }?, name: string? }? = nil

-- the reported case: a call with two results and an `and` first argument
do
  local list, fits = add(target and target.ids, "a")
  assert(#list == 1 and list[1] == "a" and fits == true)
end

-- the same call through a table, with `and`, `or`, and a nil operand
do
  local ids = {}
  local holder = { ids = ids }
  local list, fits = lib.add(holder and holder.ids, "a")
  assert(list == ids and #list == 1 and fits == true)

  local none, ok = lib.add(missing and missing.ids, "b")
  assert(none ~= ids and #none == 1 and ok == true)

  local other, done = lib.add(holder.missing or holder.ids, "c")
  assert(other == ids and #ids == 2 and done == true)
end

-- a short-circuit value in a later argument, nested in `and` and `or`
do
  local a, b, c = three(1, target and target.name or "d", missing and (missing.name or "e"))
  assert(a == 1 and b == "t" and c == nil)

  local d, e, f = lib.three(target and target.name, missing or "m", target and (target.name or "x"))
  assert(d == "t" and e == "m" and f == "t")
end

-- method calls
do
  local object = { tag = "object" }
  function object:pick(value, other)
    return self.tag, value, other
  end

  local tag, value = object:pick(target and target.name, 2)
  assert(tag == "object" and value == "t")

  local tag2, value2, other2 = object:pick(missing and missing.name, target and target.name)
  assert(tag2 == "object" and value2 == nil and other2 == "t")
end

-- three and more results, and fewer values than locals
do
  local a, b, c = three(target and target.name, 2, 3)
  assert(a == "t" and b == 2 and c == 3)

  local d, e, f, g = lib.three(target and target.name, missing or 5)
  assert(d == "t" and e == 5 and f == nil and g == nil)
end

-- assignment to existing locals
do
  local list, fits, extra = nil, false, "keep"
  list, fits = add(target and target.ids, "z")
  assert(#list == 2 and fits == true and extra == "keep")

  local a, b, c = 0, 0, 0
  a, b, c = lib.three(target and target.name, missing and missing.name, 3)
  assert(a == "t" and b == nil and c == 3)
end

-- assignment to table fields
do
  local out = {}
  out.list, out.fits = lib.add(target and { "q" }, "r")
  assert(#out.list == 2 and out.list[2] == "r" and out.fits == true)

  local key = "value"
  out[key], out.other = three(target and target.name, missing or "o")
  assert(out.value == "t" and out.other == "o")
end

-- returns
do
  local function forward(holder)
    return three(holder and holder.name, holder or "none", 3)
  end

  local a, b, c = forward(target)
  assert(a == "t" and b == target and c == 3)

  local d, e, f = forward(nil)
  assert(d == nil and e == "none" and f == 3)
end

-- calls inside table constructors
do
  local all = { three(target and target.name, 2, 3) }
  assert(#all == 3 and all[1] == "t" and all[3] == 3)

  local tail = { 0, lib.three(missing and missing.name, 2, 3) }
  assert(tail[1] == 0 and tail[2] == nil and tail[3] == 2 and tail[4] == 3)

  local first = { three(target and target.name, 2, 3), 9 }
  assert(#first == 2 and first[1] == "t" and first[2] == 9)
end

-- local value lists
do
  local holder = { f = "f", x = "x" }
  local x = holder.x

  local a, b = x, holder and holder.f
  assert(a == "x" and b == "f")

  local c, d, e = x, missing and missing.name, holder or "none"
  assert(c == "x" and d == nil and e == holder)

  local f, g = holder and holder.f, x
  assert(f == "f" and g == "x")

  local h, i = x, holder.missing or holder.f
  assert(h == "x" and i == "f")
end

-- value lists of assignments
do
  local holder = { f = "f", x = "x" }
  local x = holder.x

  local a, b = 1, 2
  a, b = x, holder and holder.f
  assert(a == "x" and b == "f")

  local out = {}
  out.a, out.b = x, missing and missing.name
  assert(out.a == "x" and out.b == nil)
end

-- inlined bodies that assign a short-circuit value to a local
do
  local function step(node)
    local current = node
    current = current and current.next
    return current
  end

  local chain = { next = { next = false } }
  local x = chain.next

  local a, b = x, step(chain)
  assert(a == chain.next and b == chain.next)

  local c, d = step(chain), x
  assert(c == chain.next and d == chain.next)

  local e, f = step(nil), step(chain.next)
  assert(e == nil and f == false)
end

-- other operand shapes in the same positions
do
  local a, b = three(if target then target.name else nil, 2)
  assert(a == "t" and b == 2)

  local c, d = three(not (target and target.name), 2)
  assert(c == false and d == 2)

  local e, f = three(target and target.name == "t", 2)
  assert(e == true and f == 2)

  local g, h = three(target and three(target.name), 2)
  assert(g == "t" and h == 2)
end

-- varargs after a short-circuit argument
do
  local function spread(...)
    local a, b, c = three(target and target.name, ...)
    return a, b, c
  end

  local a, b, c = spread(2, 3)
  assert(a == "t" and b == 2 and c == 3)
end

-- loop control registers below the call
do
  local seen = {}
  for index = 1, 2 do
    local list, fits = add(target and { "n" }, tostring(index))
    seen[index] = #list == 2 and fits
  end
  assert(seen[1] == true and seen[2] == true)
end

return "OK"
