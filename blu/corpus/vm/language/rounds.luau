-- Short loops, whose rounds the compiler may write one after another.
local out = {}
local function put(...) table.insert(out, table.concat({...}, ',')) end
local function flush(name) print(name, table.concat(out, ' ')) out = {} end
for i = 1, 3 do put(i, i * 2, i == 2 and 'two' or '-') end flush('up')
for i = 3, 1, -1 do put(i) end flush('down')
for i = 1, 2, 0.25 do put(i) end flush('quarters')
for i = 0.1, 0.5, 0.1 do put(i) end flush('tenths')
for i = 2, 1 do put(i) end flush('none')
for i = -1, 1 do put(1 / i, 1 / -i) end flush('signs')
for i = 1, 5 do if i == 2 then continue end if i == 4 then break end put(i) end flush('control')
for i = 1, 2 do for j = 1, 3 do if j == 2 then break end put(i, j) end for j = i, 2 do put(i, j) end end flush('nested')
for i = 1, 3 do i = i * 10 put(i) end flush('changed')
for i = 1, 3 do local x = i x += 1 local y = x put(x, y) end flush('locals')
local fs = {}
for i = 1, 3 do local n = i * 2 fs[i] = function() n += i return n end end
for i = 1, 3 do put(fs[i](), fs[i]()) end flush('closures')
local function find(t, v) for i = 1, 3 do if t[i] == v then return i, 'found' end end return nil end
print(find({5, 6, 7}, 6)) print(find({5, 6, 7}, 8)) print((find({5}, 5)))
local function first() for i = 1, 3 do return i end end
print(first())
for i = 1, 2 do local a, b for _ = 1, 2 do put(tostring(a), tostring(b)) a, b = i, a end end flush('fresh')
for i = 1, 3 do repeat local z = i if z == 2 then break end put(z) until z > 0 end flush('repeat')
print(pcall(function() for i = 1, 3, 0 do return i end end))
print(coroutine.wrap(function() for i = 1, 3 do coroutine.yield(i) end end)())
