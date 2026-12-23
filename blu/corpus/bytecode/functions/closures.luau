local constant, changed, loop = 5, 1, {}
changed = 2
local function shared() return constant end
local function reads() return changed end
local function recursive(n) return recursive(n - 1) end
for i = 1, 3 do loop[i] = function() return i, constant, shared end end
local function outer(a)
    local b = a + 1
    return function() b += 1 return function() return a + b end end
end
return shared, reads, recursive, outer
