-- Plain arithmetic: primes, divisors, random numbers and a picture of the Mandelbrot set
local function gcd(a, b)
    while b ~= 0 do a, b = b, a % b end
    return a
end

local function primes(limit)
    local composite, found = {}, {}
    for n = 2, limit do
        if not composite[n] then
            table.insert(found, n)
            for multiple = n * n, limit, n do composite[multiple] = true end
        end
    end
    return found
end

local seed = 42
local function random(limit)
    seed = (seed * 1103515245 + 12345) % 2147483648
    return seed % limit + 1
end

local function clamp(x, low, high)
    return math.max(low, math.min(x, high))
end

local function escape(cr, ci, rounds)
    local zr, zi = 0, 0
    for n = 1, rounds do
        local r2, i2 = zr * zr, zi * zi
        if r2 + i2 > 4 then return n end
        zi = 2 * zr * zi + ci
        zr = r2 - i2 + cr
    end
    return 0
end

local coprime, sum = 0, 0
for _ = 1, 300 do
    local a, b = random(100), random(100)
    if gcd(a, b) == 1 then coprime += 1 end
    sum += clamp(a - b, -20, 20)
end

local inside = 0
for y = -10, 10 do
    for x = -20, 10 do
        if escape(x / 10, y / 10, 20) == 0 then inside += 1 end
    end
end

local bits = 0
for i = 1, 200 do bits = bit32.bxor(bit32.lshift(bits, 1), i) end
return `{#primes(1000)} {coprime} {sum} {inside} {bits}`
