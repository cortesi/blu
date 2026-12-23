-- What a finished block or round held is garbage by the next call.
local function count(t) collectgarbage() local n = 0 for _ in t do n += 1 end return n end
local weak = setmetatable({}, {__mode = 'v'})
for i = 1, 3 do
    print('round', i, count(weak))
    local x = {i}
    weak[i] = x
end
print(count(weak))
for i = 1, 3 do
    local x = {i}
    weak[i] = x
    local n = count(weak)
    print(i, n)
end
print(count(weak))
do local a = {} weak[1] = a a = nil print(count(weak)) end
do local a = {} weak[1] = a end
print(count(weak))
local i = 0
while i < 3 do
    local y = {i} local z = i + 1
    weak[z] = y i = z
end
print(count(weak))
local function keep(v) weak[1] = v return 1 end
print(keep({}), count(weak))
