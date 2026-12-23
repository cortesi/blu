-- Captured variables: shared, one for each round, and after their block is gone
local function counter() local n = 0 return function() n += 1 return n end, function() return n end end
local inc, get = counter() inc() inc() print(get(), inc(), get())
local inc2 = counter() print(inc2(), inc())
local fs = {} for i = 1, 3 do fs[i] = function() i += 10 return i end end
print(fs[1](), fs[1](), fs[2](), fs[3]())
local ws = {} local i = 0 while i < 3 do i += 1 local j = i ws[i] = function() j += 1 return j end end
print(ws[1](), ws[1](), ws[2]())
local x = 1 local function outer() local function inner() x += 1 return x end return inner end
print(outer()(), outer()(), x)
local function rec(n) if n == 0 then return 0 end return n + rec(n - 1) end print(rec(100))
local up = {} for k, v in pairs({a = 1}) do up[k] = function() return k, v end end print(up.a())
do local z = 5 up.z = function() return z end z = 6 end print(up.z())
local function mk(a) return function(b) return function(c) return a + b + c end end end print(mk(1)(2)(3))
repeat local r = 1 up.r = function() return r end r = 2 until r == 2 print(up.r())
