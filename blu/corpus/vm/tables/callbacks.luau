-- The functions of `table` that may call the script: sort, find, foreach and foreachi.
local function try(f, ...) print(pcall(f, ...)) end
local function list(t) local out = {} for i = 1, #t do out[i] = tostring(t[i]) end return table.concat(out, " ") end
local function sorted(t, f) table.sort(t, f) return list(t) end
print(sorted({}), sorted({1}), sorted({2, 1}), sorted({3, 1, 2, 5, 4, 3, 1}), sorted({"b", "a", "C", "", "aa", "\0"}), sorted({0.5, -1, math.huge, -math.huge, 0}))
print(sorted({3, 1, 2}, function(a, b) return a > b end), sorted({"bb", "a", "ccc"}, function(a, b) return #a > #b end))
local pairs_ = {} for i = 1, 30 do pairs_[i] = {key = i % 4, at = i} end
table.sort(pairs_, function(a, b) return a.key < b.key end) local order = {} for i, p in pairs_ do order[i] = p.key .. ":" .. p.at end print(table.concat(order, " "))
local seed = 7 local many = {} for i = 1, 500 do seed = (seed * 1103515245 + 12345) % 2^31 many[i] = seed % 1000 end
print(sorted(table.clone(many)) == sorted(table.clone(many), function(a, b) return a < b end), many[1], many[500])
print(sorted({3, 0/0, 1, 2, 0/0, 0}), sorted({5, 4, 3, 2, 1}, function() return true end), sorted({5, 4, 3, 2, 1}, function() return false end))
local calls = {} sorted({4, 2, 3, 1, 5}, function(a, b) calls[#calls + 1] = a .. "<" .. b return a < b end) print(table.concat(calls, " "))
local meta = {__lt = function(a, b) return a.n < b.n end, __tostring = function(a) return "#" .. a.n end} local function box(n) return setmetatable({n = n}, meta) end
print(sorted({box(3), box(1), box(2)}))
try(table.sort, {1, "a", 2}) try(table.sort, {{}, {}}) try(table.sort, {3, 2, 1}, function(a, b) error("stop at " .. a) end) try(table.sort) try(table.sort, {}, 1) try(table.sort, {1, 2}, {}) try(table.sort, 5)
local changing = {3, 2, 1} table.sort(changing, function(a, b) changing[5] = 0 return a < b end) print(list(changing))
local co = coroutine.wrap(function() local t = {3, 1, 2} table.sort(t, function(a, b) return a < b end) return list(t) end) print(co())

local eq = {__eq = function(a, b) return a.n == b.n end} local function same(n) return setmetatable({n = n}, eq) end
print(table.find({1, 2, 3, 2}, 2), table.find({1, 2, 3, 2}, 2, 3), table.find({1, 2}, 9), table.find({"a", "b"}, "b"), table.find({}, 1), table.find({1, nil, 3}, 3), table.find({same(1), same(2)}, same(2)), table.find({same(1), {}, 5, same(2)}, same(2)), table.find({same(1)}, same(3)))
try(table.find) try(table.find, {}) try(table.find, {1}, nil) try(table.find, {1}, 1, 0) try(table.find, {1}, 1, "a") try(table.find, 1, 1) try(table.find, {1, 2}, 2, 1.5)

table.foreach({10, 20, x = 30}, print) print(table.foreach({1, 2, 3}, function(k, v) if v == 2 then return "found", k end end))
table.foreachi({10, 20, nil, 40}, print) print(table.foreachi({1, 2, 3}, function(i, v) if v == 2 then return false end end))
local grown = {1, 2} table.foreach(grown, function(k, v) grown[k + 10] = v end) print(#grown, grown[11], grown[12])
try(table.foreach) try(table.foreach, {}) try(table.foreach, {}, 1) try(table.foreach, 1, print) try(table.foreachi, {}, nil) try(table.foreachi) try(table.foreachi, {1}, function() error("inside") end)
