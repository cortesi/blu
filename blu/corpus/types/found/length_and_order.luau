--!strict
local function count(a) return #a end
print(count({1}) + count("a"))
count(1)
count(nil)
count()
local function twice(b) return count(b) * 2 end
twice(true)
twice({})
local function most(a, b) if a < b then return b end return a end
local n: number = most(1, 2)
local s: string = most("a", "b")
most({}, {})
local function outer(a) return function() return #a end end
outer(1)
local function maybe(a) if a then return #a end return 0 end
maybe(nil)
local function optional(text: string?) return count(text) end
local function generic<T>(value: T) return count(value) + #value end
local class = {__len = function() return 1 end, __lt = function() return true end}
class.__index = class
local sized = setmetatable({}, class)
count(sized)
most(sized, sized)
local ofNumbers: (number) -> number = count
local ofStrings: (string) -> number = count
for _ in count do end
