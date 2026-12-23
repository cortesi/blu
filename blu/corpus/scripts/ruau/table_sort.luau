-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
--
-- Ruau-owned conformance script.
-- Source: upstream/conformance/sort.luau, the in-scope correctness cases:
--   lines 5-34   (checksort helper; edge, small, large, duplicate, predicate sorts)
--   lines 37-43  (readonly-table refusal and argument validation)
--   lines 46-57  (legacy `check` helper and month-string sort)
--   lines 98-100 (byte-order sort over strings with embedded NUL and high bytes)
--   lines 109-114 (`__lt`-metatable comparator sort)
-- The one raw 0xe1 byte in the upstream byte-order case is written as the `\xe1`
-- escape here so this owned script stays UTF-8; the sorted bytes are identical.
--
-- Omitted (left in the verbatim upstream export as documented non-goals):
--   * The `limit = 30000` timing sorts (upstream lines 59-96): a resource-profile
--     section that overruns the conformance gas budget; not a correctness case.
--   * The "invalid order function" detection (upstream lines 102-107) and the
--     "quicksort killer / degrade to heap sort" case (upstream lines 116-158):
--     both are introsort-implementation-specific. Ruau ships a stable merge sort
--     (O(n log n) guaranteed, DoS-resistant under adversarial comparators), which
--     does not partition, so it neither detects an invalid order function the way
--     a quicksort does nor degrades to heap sort.
--
-- Execution features: none. Compiler flags: none. RuntimeCapabilities: production.
-- Conformance-only limits: none.

print("testing table.sort correctness from sort.luau")

function checksort(t, f, ...)
  assert(#t == select('#', ...))
  local copy = table.clone(t)
  table.sort(copy, f)
  for i=1,#t do assert(copy[i] == select(i, ...)) end
end

-- basic edge cases
checksort({}, nil)
checksort({1}, nil, 1)

-- small inputs
checksort({1, 2}, nil, 1, 2)
checksort({2, 1}, nil, 1, 2)

checksort({1, 2, 3}, nil, 1, 2, 3)
checksort({2, 1, 3}, nil, 1, 2, 3)
checksort({1, 3, 2}, nil, 1, 2, 3)
checksort({3, 2, 1}, nil, 1, 2, 3)
checksort({3, 1, 2}, nil, 1, 2, 3)

-- "large" input
checksort({3, 8, 1, 7, 10, 2, 5, 4, 9, 6}, nil, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10)
checksort({"Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"}, nil, "Apr", "Aug", "Dec", "Feb", "Jan", "Jul", "Jun", "Mar", "May", "Nov", "Oct", "Sep")

-- duplicates
checksort({3, 1, 1, 7, 1, 3, 5, 1, 9, 3}, nil, 1, 1, 1, 1, 3, 3, 3, 5, 7, 9)

-- predicates
checksort({3, 8, 1, 7, 10, 2, 5, 4, 9, 6}, function (a, b) return a > b end, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1)

-- can't sort readonly tables
assert(pcall(table.sort, table.freeze({2, 1})) == false)

-- first argument must be a table, second argument must be nil or function
assert(pcall(table.sort) == false)
assert(pcall(table.sort, "abc") == false)
assert(pcall(table.sort, {}, 42) == false)
assert(pcall(table.sort, {}, {}) == false)

-- legacy Lua tests
function check (a, f)
  f = f or function (x,y) return x<y end;
  for n=table.getn(a),2,-1 do
    assert(not f(a[n], a[n-1]))
  end
end

a = {"Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep",
     "Oct", "Nov", "Dec"}

table.sort(a)
check(a)

-- byte-order sort: embedded NUL and a high (0xe1) byte sort by raw byte value
a = {"\xe1lo", "\0first :-)", "alo", "then this one", "45", "and a new"}
table.sort(a)
check(a)

-- comparator via a per-element `__lt` metamethod
tt = {__lt = function (a,b) return a.val < b.val end}
a = {}
for i=1,10 do  a[i] = {val=math.random(100)}; setmetatable(a[i], tt); end
table.sort(a)
check(a, tt.__lt)
check(a)

return"OK"
