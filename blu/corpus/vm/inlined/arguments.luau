local function both(a, b) return a and b end
local function either(a, b) return a or b end
local function pick(a, b) return if a then b else a end
local function build(a, b) return {a, b, a} end
local function twice(a, b) return a .. b .. a end
local function nested(a, b) return both(b, either(a, b)) end
local x, y = 1, 2
x = both(y, x) print(x)
x = either(false, x) print(x)
x = pick(y, x) print(x)
x = twice(y, x) print(x)
x = nested(y, x) print(x)
x = build(y, x) print(#x, x[1], x[2], x[3])
x, y = both(y, y), either(nil, 5) print(x, y)
local p = 7
p = both(p == 7, p) print(p)
local function swap(a, b) return b, a end
x, y = swap(x, y) print(x, y)
local function grow(a) a = a + 1 return a end
local q = 1 print(grow(q), q) q = grow(q) + grow(q) print(q)
local c = 0
local function inc() c += 1 return c end
print(both(c, inc()), c) print(either(c, inc()), c)
local function take(a, b) c = 100 return a end
print(take(c, 1), c)
print((take(c)), select('#', take()), select('#', swap(1)))
local fs = {}
for i = 1, 3 do fs[i] = function() return grow(i) end end
print(fs[1](), fs[2](), fs[3]())
local m = setmetatable({}, {__add = function(a, b) return b end, __eq = function() return true end, __index = function(t, k) return k end})
local function add(a, b) return a + b end
local function key(a, k) return a[k] end
print(add(m, 4))
print(key(m, 'k'), key(m, 1.5), pcall(function() return key(nil, 'k') end))
local function same(a, b) return a == b end
local function sign(x) if x < 0 then return -1 elseif x > 0 then return 1 end return x end
local nan = 0 / 0
print(same(nan, nan), same(0, -0), 1 / sign(-0), 1 / sign(0), sign(nan) ~= sign(nan))
local function negate(x) return -x end
print(1 / negate(0), 1 / negate(-0), 1 / (negate(0) + 0))
do
    local max = math.max
    local function top(a, b) return math.max(a, b) end
    print(top(1, 2), max(1, 2))
end
local function nothing() end
local function maybe(x) if x then return x end end
local a, b, c = nothing(), maybe(false), maybe(3)
print(a, b, c, (nothing()), select('#', nothing(), nothing()), #{nothing(), maybe(1)})
while maybe(c) do c = c > 1 and c - 1 or nil end
print(c)
local function first(...) return (...) end
print(first(1, 2), first())
local function fact(n) if n < 2 then return 1 end return n * fact(n - 1) end
print(fact(10))
