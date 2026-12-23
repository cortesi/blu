for i = 1, 3 do print(i) end
for i = 3, 1, -1 do print(i) end
for i = 1, 0 do print("never") end
for i = 0, 1, 0.25 do print(i) end
for i = 1, 3 do local j = i i = 10 print(i, j) end
for i = "1", "2" do print(i, type(i)) end
for i, v in {10, 20, 30} do print(i, v) end
for i, v in ipairs({1, 2, nil, 4}) do print(i, v) end
for k, v in next, {5} do print(k, v) end
local function range(n, i) i += 1 if i <= n then return i, i * i end end
for i, sq in range, 3, 0 do print(i, sq) end
for a, b, c, d in pairs({x = 1}) do print(a, b, c, d) end
for i = 1, 5 do if i == 2 then continue end if i == 4 then break end print("c", i) end
local n = 0 while true do n += 1 if n > 5 then break end end print(n)
repeat local done = n > 7 n += 1 until done print(n)
local t = {} for i = 1, 10 do t["k" .. i] = i end
for k in pairs(t) do t[k] = nil end print(next(t))
local order = {} for i = 1, 20 do order["n" .. i] = i end for k, v in pairs(order) do if v % 7 == 0 then print(k, v) end end
for i = 1, 2 do for j = 1, 2 do print(i, j) end end
for i = 9007199254740990, 9007199254740992 do print(i) if i == 9007199254740992 then break end end
