--!strict
local function max(a, b) if a < b then return b end return a end
local function outer(a, b) return max(a, b) end
print(max(1, "a"), outer("a", 1), max({}, 1))
-- Of these, nothing is wrong.
print(max(1, 2), max("a", "b"), outer(1, 2))
local later = setmetatable({}, { __lt = function(a: any, b: any) return true end })
print(max(later, later))
local unknown: any = 1
print(max(unknown, "a"))
