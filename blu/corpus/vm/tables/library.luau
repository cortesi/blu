-- `table`, without callbacks.
local function try(f, ...) print(pcall(f, ...)) end
local function show(t) local out = {} for k, v in t do out[#out + 1] = tostring(k) .. "=" .. tostring(v) end return "{" .. table.concat(out, " ") .. "}" end
local t = {1, 2, 3}
table.insert(t, 4) table.insert(t, 1, 0) table.insert(t, 3, "m") print(show(t), #t) table.insert(t, 10, "far") print(show(t), #t) table.insert(t, 0, "zero") print(show(t))
t = {1, 2, 3, 4, 5} print(table.remove(t), table.remove(t, 1), table.remove(t, 2), show(t)) print(table.remove(t, 9)) print(table.remove(t, 0)) print(table.remove({})) print(select("#", table.remove({})))
local h = {} for i = 1, 40 do h[i * 3] = i end for i = 1, 5 do table.insert(h, i) end print(#h, show(h))
print(table.concat({}), table.concat({1, "a", 2.5}), table.concat({1, 2, 3}, ", "), table.concat({1, 2, 3}, "-", 2), table.concat({1, 2, 3}, "-", 2, 3), table.concat({1, 2, 3}, "-", 3, 2), table.concat({[5] = "x"}, "", 5, 5), table.concat({1, 2}, 0))
print(table.unpack({1, 2, 3})) print(table.unpack({1, 2, 3}, 2)) print(table.unpack({1, 2, 3}, 2, 5)) print(table.unpack({}, 1, 3)) print(table.unpack({1}, 2)) print(unpack({1, nil, 3}, 1, 3)) print(select("#", table.unpack({}, 1, 200)))
print(show(table.pack())) print(show(table.pack(1, nil, 3))) print(table.pack(nil, nil).n, #table.pack(7, 8))
print(show(table.create(3, "x")), #table.create(5), show(table.create(0)), show(table.create(2.9, 1)))
print(show(table.move({1, 2, 3}, 1, 3, 2)), show(table.move({1, 2, 3}, 2, 3, 1)), show(table.move({1, 2, 3}, 1, 3, 1, {})), show(table.move({1, 2, 3}, 1, 0, 1)), show(table.move({1, 2, 3}, 1, 3, 5, {9})), show(table.move({1, 2, 3}, 0, 5, 1, {})))
print(show(table.move({[1] = "a", [1000000] = "b"}, 1, 1000000, 2, {})), show(table.move({5, 6}, 1, 2^20, 3, {1, 2, 3, 4})), pcall(table.move, {5, 6}, 1, 2^30, 3, {1, 2, 3, 4}), show(table.move({[-5] = 1}, -5, -5, -7)))
print(table.maxn({}), table.maxn({1, 2, 3}), table.maxn({[10] = 1, [2.5] = 1, x = 1}), table.maxn({[-1] = 1}), table.getn({1, 2}), rawlen({1, 2}))
local c = {1, 2, x = 3} table.clear(c) print(show(c), #c) c.y = 1 c[1] = 2 print(show(c))
local meta = {__index = {z = 1}} local from = setmetatable({1, a = 2}, meta) local copy = table.clone(from) copy[1] = 9 print(from[1], copy[1], copy.a, copy.z, getmetatable(copy) == meta)
local frozen = table.freeze({1, a = 2}) print(table.isfrozen(frozen), table.isfrozen({}), table.isfrozen(table.clone(frozen)), frozen.a)
try(function() frozen.a = 1 end) try(function() frozen[1] = 1 end) try(function() frozen.new = 1 end) try(rawset, frozen, 1, 1) try(table.insert, frozen, 1) try(table.remove, frozen) try(table.sort, frozen) try(table.clear, frozen) try(table.freeze, frozen)
try(setmetatable, frozen, {}) try(table.move, {1}, 1, 1, 1, frozen) try(table.freeze, setmetatable({}, {__metatable = 1})) try(table.clone, setmetatable({}, {__metatable = false})) try(table.remove, table.freeze({}))
try(table.insert) try(table.insert, {}) try(table.insert, {}, 1, 2, 3) try(table.insert, {}, "a", 2) try(table.insert, 1, 2) try(table.insert, {}, nil) try(table.remove, 5) try(table.remove, {1}, "a") try(table.concat) try(table.concat, {{}}) try(table.concat, {1, nil, 3}, "", 1, 3)
try(table.concat, {1}, {}) try(table.unpack) try(table.unpack, {}, 1, 1e8) try(table.unpack, {}, -2^53, 2^53) try(table.create) try(table.create, -1) try(table.create, 1e9) try(table.create, "x") try(table.move) try(table.move, {}, 1, 2) try(table.move, {}, 1, 2, 3, 4)
try(table.move, {}, 1, 2^31, 1) try(table.move, {}, 1, 2, 2^31) try(table.clone) try(table.freeze, 1) try(table.isfrozen) try(table.maxn) try(table.getn, "a") try(table.clear, nil)
