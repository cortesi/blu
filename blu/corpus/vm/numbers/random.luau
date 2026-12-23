-- The same seed gives the same numbers as Ruau.
for _, seed in {0, 1, 42, -7, 2^31, 2^40 + 5, 3.9} do
    math.randomseed(seed)
    print(seed, math.random(), math.random(10), math.random(-5, 5), math.random(1, 2^31 - 1), math.random(3, 3), math.random())
end
local seen = {}
for _ = 1, 1000 do seen[math.random(6)] = true end
print(#seen)

local function try(f, ...) print(pcall(f, ...)) end
try(math.random, 0) try(math.random, 5, 4) try(math.random, -2^31, 2^31 - 1) try(math.random, 1, 2, 3) try(math.random, "a") try(math.randomseed)
try(math.random, {}) try(math.random, 1, nil) try(math.random, -2^31, 2^31 - 2)
