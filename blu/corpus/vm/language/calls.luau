-- Arguments and results, in every number
local function none() end
local function three() return 1, 2, 3 end
print(none(), three(), (three()))
print((none()))
print(three(), none())
local a, b, c, d = three() print(a, b, c, d)
local t = {three(), three()} print(#t, t[4])
print(select("#", three(), three()), select(-1, three()))
local function count(...) return select("#", ...) end
print(count(), count(nil), count(nil, nil), count(three(), nil))
local function va(x, ...) local y, z = ... return x, y, z, ... end
print(va()) print(va(1)) print(va(1, 2)) print(va(1, 2, 3, 4))
print((function(...) return ... end)(5, 6))
local function deep(n) if n == 0 then return "bottom" end return deep(n - 1) end
print(deep(5000))
local obj = {n = 3} function obj:add(k) return self.n + k end print(obj:add(4), obj.add(obj, 5))
print(type(print), print == print, three == none)
