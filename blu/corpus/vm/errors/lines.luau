-- The line of an operator with a constant, when it spreads over more than one.
local function id(...) return ... end
local x = 'x'
local two = 2
local function try(f) print(pcall(f)) end
try(function() return id(
    x) >= 1 end)
try(function() return id(
    x) >=
    1 end)
try(function() return 1 <
    x end)
try(function() return 1 <
    id(
    x) end)
try(function() return (
    2) * x end)
try(function() return 2 *
    x end)
try(function() return 2 - id(
    {}) end)
try(function() return two + id(

    {}) end)
try(function() if x <
    two then return 1 end end)
try(function() return id(
    x) < two end)
try(function() return id({}) + (
    2) end)
-- The same where the value is only known in one place: in a round of a short loop, or in a small function.
try(function() for i = 1, 3 do local v = x .. (t == nil
    == (0 == i)) end end)
try(function() for i = 1, 3 do local v = x + (
    i * 2) end end)
try(function() for i = 1, 3 do local v = id(
    x) <
    i + 1 end end)
local function pick(a, b) return x < (b
    or a) end
try(function() return pick(
    1) end)
try(function()
    local n = 0
    for i = 1, 3 do
        n += if i == 2 then
            {} else i
    end
end)
try(function()
    for i = 3, 1, -1 do
        if i == 1 then error('at ' .. i) end
    end
end)
local function choose(a, b) return x < (if a then b else
    x) end
try(function() return choose(
    true, 1) end)
try(function() for i = 1, 2 do local v = x .. (i == 1 and
    t) end end)
try(function() for i = 1, 2 do local v = x .. ((i == 3 or {}) or
    1) end end)
