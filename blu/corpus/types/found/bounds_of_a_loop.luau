--!strict
local n = 1
for i = 1, n do n = "x" end
local t = {1, 2}
for _, v in t do t = "done" print(v + 1) end
local last = 3
while math.random() > 0.5 do
    for i = 1, last do last = "x" end
end
