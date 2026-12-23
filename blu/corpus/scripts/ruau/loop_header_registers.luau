-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
--
-- Ruau-owned conformance script.
-- Source: Ruau original. A numeric `for` keeps its limit, step, and index in
-- three registers. The compiler did not reserve them before it compiled the
-- header values, so the temporaries of the limit and the step could take the
-- index register after it held the start value. `for k = 1, #t + #u do`
-- started at `#u` instead of 1, and a step with a call argument lost the
-- start value. The cases cover the limit, the step, and the start value with
-- arithmetic, `and` and `or`, calls, method calls, groups, and casts; loop
-- variables that the body assigns; nested loops; generic `for` value lists;
-- and `while` and `repeat` conditions.
--
-- Omitted: nothing. The script has no upstream counterpart.
--
-- Execution features: none. Compiler flags: none. RuntimeCapabilities: production.
-- Conformance-only limits: none.

print("testing the registers of loop headers")

local function joined(list)
  return table.concat(list, ",")
end

local function plus(a, b)
  return a + b
end

local function id(value)
  return value
end

local function iter(list, index)
  index += 1
  if list[index] ~= nil then
    return index, list[index]
  end
  return nil
end

local function over(list)
  return iter, list, 0
end

-- Calls through `lib` read their function from a table field.
local lib = { plus = plus, id = id, over = over }

-- the reported case
do
  local t, u = { 1, 2 }, { 3, 4 }
  local first_two: number? = nil
  for k = 1, #t + #u do
    first_two = first_two or k
  end
  local first_one: number? = nil
  for k = 1, #t + 2 do
    first_one = first_one or k
  end
  local limit = #t + #u
  local first_local: number? = nil
  for k = 1, limit do
    first_local = first_local or k
  end
  assert(first_two == 1 and first_one == 1 and first_local == 1)
end

-- arithmetic, index expressions, `and`, and `or` in the header
do
  local t, u = { 1, 2 }, { 3, 4 }
  local seen = {}
  for k = 1, #t + #u do
    table.insert(seen, k)
  end
  assert(joined(seen) == "1,2,3,4")

  seen = {}
  for k = 1, 9, #t + #u - 1 do
    table.insert(seen, k)
  end
  assert(joined(seen) == "1,4,7")

  seen = {}
  for k = #t - 1, u[1] + u[2] - t[2] * 2, t and #t or 1 do
    table.insert(seen, k)
  end
  assert(joined(seen) == "1,3")

  local box = { limit = 3 }
  local none = nil
  seen = {}
  for k = 1, box and box.limit or 10 do
    table.insert(seen, k)
  end
  assert(joined(seen) == "1,2,3")

  seen = {}
  for k = 1, none and none.limit or 2 do
    table.insert(seen, k)
  end
  assert(joined(seen) == "1,2")

  seen = {}
  for k = 1, 4, (box and box.limit) - 1 do
    table.insert(seen, k)
  end
  assert(joined(seen) == "1,3")
end

-- calls, method calls, groups, and casts in the header
do
  local t, u = { 1, 2 }, { 3, 4 }
  local seen = {}
  for k = lib.plus(#t, -1), lib.plus(#t, 1), lib.plus(1, 0) do
    table.insert(seen, k)
  end
  assert(joined(seen) == "1,2,3")

  seen = {}
  for k = plus(#t, -1), plus(#t, 1) do
    table.insert(seen, k)
  end
  assert(joined(seen) == "1,2,3")

  seen = {}
  for k = 1, 10, lib.plus(#t, 1) do
    table.insert(seen, k)
  end
  assert(joined(seen) == "1,4,7,10")

  seen = {}
  for k = 1, (lib.plus(1, 1)) do
    table.insert(seen, k)
  end
  assert(joined(seen) == "1,2")

  seen = {}
  for k = 1, lib.plus(1, 1) :: number do
    table.insert(seen, k)
  end
  assert(joined(seen) == "1,2")

  local counter = { n = 3 }
  function counter:limit(extra)
    return self.n + extra
  end

  seen = {}
  for k = 1, counter:limit(#t - 2) do
    table.insert(seen, k)
  end
  assert(joined(seen) == "1,2,3")

  seen = {}
  for k = counter:limit(-2), counter:limit(0), counter:limit(-1) do
    table.insert(seen, k)
  end
  assert(joined(seen) == "1,3")

  seen = {}
  for k = 1, math.max(#t, #u) do
    table.insert(seen, k)
  end
  assert(joined(seen) == "1,2")
end

-- loop variables that the body assigns
do
  local t, u = { 1, 2 }, { 3, 4 }
  local seen = {}
  for k = lib.plus(#t, -1), #t + #u do
    k = k * 10
    table.insert(seen, k)
  end
  assert(joined(seen) == "10,20,30,40")

  seen = {}
  for k = #t + #u, 1, -(#t - 1) do
    k += 0.5
    table.insert(seen, k)
  end
  assert(joined(seen) == "4.5,3.5,2.5,1.5")

  seen = {}
  for k = 1, lib.plus(#t, 1), lib.plus(#u, 0) do
    k = -k
    table.insert(seen, k)
  end
  assert(joined(seen) == "-1,-3")
end

-- nested loops whose headers read the outer loop
do
  local t, u = { 1, 2 }, { 3, 4 }
  local seen = {}
  for i = 1, #t + #u - 2 do
    for j = i, #t * #u - 2, #u - 1 do
      table.insert(seen, i * 10 + j)
    end
  end
  assert(joined(seen) == "11,12,22")
end

-- generic `for` value lists
do
  local t = { items = { "a", "b" } }
  local seen = {}
  for _, value in next, t and t.items or {} do
    table.insert(seen, value)
  end
  assert(joined(seen) == "a,b")

  seen = {}
  for _, value in lib.over(t and t.items) do
    table.insert(seen, value)
  end
  assert(joined(seen) == "a,b")

  seen = {}
  for _, value in iter, t.items, #t.items - 2 do
    table.insert(seen, value)
  end
  assert(joined(seen) == "a,b")

  seen = {}
  for _, value in lib.id(iter), lib.id(t.items), lib.plus(0, 0) do
    table.insert(seen, value)
  end
  assert(joined(seen) == "a,b")

  seen = {}
  for _, value in iter, t.items, 0, lib.plus(1, 2) do
    table.insert(seen, value)
  end
  assert(joined(seen) == "a,b")
end

-- `while` and `repeat` conditions
do
  local t, u = { 1, 2 }, { 3, 4 }
  local i = 0
  while i < #t + #u and (t[i + 1] or u[i - 1]) do
    i += 1
  end
  assert(i == 4)

  local j = 0
  repeat
    j += 1
  until j >= #t + #u or not (t[j] or u[j - 2])
  assert(j == 4)
end

return "OK"
