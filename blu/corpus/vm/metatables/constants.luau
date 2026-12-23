-- A constant on either side of an operator keeps its place.
local function show(v) return type(v) == 'table' and 'm' or tostring(v) end
local function say(name) return function(a, b) print(name, show(a), show(b)) return name end end
local m = setmetatable({}, {__add = say('add'), __mul = say('mul'), __sub = say('sub'), __div = say('div')})
print(m + 2, 2 + m, m * 3, 3 * m, m - 4, 4 - m, m / 5, 5 / m)
local function try(f, ...) print(pcall(f, ...)) end
for _, v in {'x', '7', true, m, print} do
    try(function() return v < 1 end)
    try(function() return 1 < v end)
    try(function() return v <= 1 end)
    try(function() return 1 >= v end)
    try(function() if v > 1 then return 'yes' end return 'no' end)
    try(function() while 1 > v do return 'yes' end return 'no' end)
    if v ~= m then try(function() return 2 * v end) try(function() return 2 + v end) end
end
try(function(x) return x < 1 end) try(function(x) return 2 + x end)
local nan = 0 / 0
local function orders(x)
    local out = {}
    if x < 1 then table.insert(out, 'lt') end
    if x <= 1 then table.insert(out, 'le') end
    if x > 1 then table.insert(out, 'gt') end
    if x >= 1 then table.insert(out, 'ge') end
    if not (x < 1) then table.insert(out, 'not lt') end
    if not (x <= 1) then table.insert(out, 'not le') end
    if not (1 < x) then table.insert(out, 'not gt') end
    if not (1 <= x) then table.insert(out, 'not ge') end
    return table.concat(out, ' ') .. ' ' .. tostring(x < 1 and 1 >= x) .. ' ' .. tostring(1 > x or x == 1)
end
print(orders(0)) print(orders(1)) print(orders(2)) print(orders(nan)) print(orders(-0)) print(orders(math.huge))
print(1 / (-0 + -0), 1 / (0 * -1), 2 * nan ~= 2 * nan)
local zero = 0
print(1 / (-1 * zero), 1 / (0 + -zero), 1 / (-0 + -zero))
