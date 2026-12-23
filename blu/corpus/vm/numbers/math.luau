-- Every function of `math`, on ordinary and odd numbers.
-- Sines, logarithms and the like may differ in the last digit, so this shows 13 digits of anything with a fraction.
local function short(...)
    local all = {...}
    for i, n in all do if type(n) == "number" and n ~= math.floor(n) then all[i] = string.format("%.13g", n) end end
    return unpack(all)
end
local odd = {0, -0, 1, -1, 0.5, -0.5, 1.5, 2.5, -2.5, 3.7, -3.7, 10, 1e10, -1e10, 2^52 + 0.5, 1e300, 5e-324, math.huge, -math.huge, 0/0}

for _, name in {"abs", "acos", "asin", "atan", "ceil", "cos", "cosh", "deg", "exp", "floor", "frexp", "isfinite", "isinf", "isnan",
    "log", "log10", "modf", "rad", "round", "sign", "sin", "sinh", "sqrt", "tan", "tanh"} do
    for _, n in odd do print(name, n, short(math[name](n))) end
end

for _, name in {"atan2", "fmod", "pow", "max", "min", "ldexp"} do
    for _, a in {0, -0, 1, -2.5, 7, 1e10, math.huge, 0/0} do
        for _, b in {0, -0, 1, 2, -2, 3.5, -7, math.huge, 0/0} do print(name, a, b, short(math[name](a, b))) end
    end
end

print(short(math.log(8, 2), math.log(1000, 10), math.log(82, 3), math.log(2, nil)))
print(math.max(1), math.max(3, 9, 2, 8), math.min(3, 9, 2, 8), math.max(0/0, 1), math.max(1, 0/0))
print(math.clamp(5, 1, 3), math.clamp(-5, 1, 3), math.clamp(2, 1, 3), math.clamp(0/0, 1, 3))
print(math.lerp(1, 5, 0.25), math.lerp(1, 5, 1), math.map(5, 0, 10, 100, 200), math.map(1, 1, 1, 0, 1))
print(math.pi, math.tau, math.e, math.phi, math.sqrt2, math.huge, math.nan)

for _, at in {{0.5}, {1.5, 2.5}, {-3.25, 7.75, 12.125}, {455.7204209769105, 340.80410508750134, 121.80087666537628}, {1, 2, 3}, {-0.1, 300.3}} do
    print("noise", math.noise(unpack(at)))
end

-- Text that holds a number will do.
print(math.floor("3.7"), math.max("10", 9), math.sqrt(" 16 "), math.floor("0x10"))

local function try(f, ...) print(pcall(f, ...)) end
try(math.floor) try(math.floor, nil) try(math.floor, "x") try(math.floor, {}) try(math.max) try(math.max, 1, {}) try(math.min, 1, 2, "a")
try(math.clamp, 1, 3, 2) try(math.clamp, 1, 0/0, 2) try(math.clamp, 1, 2) try(math.pow, 1) try(math.log, 1, "b") try(math.log, 1, "10")
try(math.noise, 1, true) try(math.lerp, 1, 2) try(math.map, 1, 2, 3, 4) try(math.isnan) try(math.frexp, "z") try(math.atan2, 1, nil)
