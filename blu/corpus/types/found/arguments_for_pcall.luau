--!strict
local function count(a) return #a end
local function max(a, b) if a < b then return b end return a end
print(pcall(count, 1), pcall(max, 1, "a"), xpcall(max, print, 1, "a"))
-- Of these, nothing is wrong.
print(pcall(count, "abc"), pcall(count, {}), pcall(max, 1, 2), xpcall(max, print, "a", "b"))
