-- With getfenv. A function is loaded after its arguments, here by a handler that makes calls of its own.
local select = select
local function count(...) return select("#", ...) end
local function five() return 1, 2, 3, 4, 5 end
local env = setmetatable({}, {__index = function(_, name)
    local t = {five()}
    if name == "math" then return {max = count} end
    return function(...) return name, #t, ... end
end})
local function f(...) return pcall(five, ...), math.max(...), select(...) end
print(setfenv(f, env)(2, 3, 9, 4))
