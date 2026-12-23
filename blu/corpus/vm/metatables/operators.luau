local mt = {} local function new(v) return setmetatable({v = v}, mt) end local function val(x) return type(x) == "table" and x.v or x end
for _, op in {"add", "sub", "mul", "div", "mod", "pow", "idiv", "concat"} do mt["__" .. op] = function(a, b) return op .. "(" .. val(a) .. "," .. val(b) .. ")" end end
mt.__unm = function(a) return "unm " .. a.v end mt.__len = function(a) return a.v end mt.__call = function(self, ...) return self.v, ... end
mt.__eq = function(a, b) return a.v == b.v end mt.__lt = function(a, b) return a.v < b.v end mt.__le = function(a, b) return a.v <= b.v end
mt.__tostring = function(a) return "<" .. a.v .. ">" end
local a, b = new(1), new(2)
print(a + b, a - 1, 2 * a, a / b, a % b, a ^ b, a // b, 5 + a) print(a .. b, a .. "x", "x" .. a, 1 .. a, "p" .. "q" .. a, a .. "p" .. "q")
print(-a, #a, a(7, 8), a()) print(a == b, a == new(1), a ~= b, a < b, a <= b, a > b, a >= b, not (a < b)) print(tostring(a), a, b)
if a < b then print("less") end if not (a == b) then print("differ") end while a > b do end print(a == 1, a == nil)
print(pcall(function() return a < 1 end)) local other = setmetatable({}, {__eq = function() return true end}) print(a == other)
print(pcall(function() return #setmetatable({}, {__len = function() return "x" end}) end)) print(pcall(tostring, setmetatable({}, {__tostring = function() return {} end}))) print(tostring(setmetatable({}, {__tostring = function() return 5 end})))
local le = setmetatable({}, {__lt = function() return true end}) local le2 = setmetatable({}, getmetatable(le)) print(le <= le2, le >= le2)
local callable = setmetatable({}, {__call = setmetatable({}, {__call = function() return 1 end})}) print(pcall(callable)) print(pcall(a, 1, 2))
print(select("#", a .. b .. a)) local t = setmetatable({}, {__add = function(x, y) return 1, 2 end}) print((t + t), t + t)
