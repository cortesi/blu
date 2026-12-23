-- Every function of `vector`.
local a, b, c = vector.create(1, 2, 3), vector.create(-4.5, 0, 6), vector.create(0/0, math.huge, -0)
print(a, b, c, vector.zero, vector.one, vector.create(1, 2), typeof(a))

for _, name in {"abs", "ceil", "floor", "magnitude", "normalize", "sign"} do
    for _, v in {a, b, c, vector.zero, vector.create(0.1, -0.2, 2.5)} do print(name, v, vector[name](v)) end
end
for _, name in {"angle", "cross", "dot", "max", "min"} do
    for _, v in {a, b, vector.zero} do for _, w in {a, b, vector.one} do print(name, v, w, vector[name](v, w)) end end
end

print(vector.max(a, b, vector.create(9, 9, 0)), vector.min(a, b, vector.create(9, -9, 0)), vector.max(a))
print(vector.angle(a, b, vector.one), vector.angle(b, a, vector.one), vector.angle(a, b, nil))
print(vector.clamp(b, vector.zero, vector.one), vector.clamp(a, vector.zero, vector.create(2, 2, 2)))
print(vector.lerp(a, b, 0.5), vector.lerp(a, b, 1), vector.lerp(a, b, "0.25"))
print(a + b, a - b, a * b, a / b, -a, a * 2, 2 * a, a / 2, a // 2, a == vector.create(1, 2, 3), a ~= b, a.x, a.Y, a.z)

local function try(f, ...) print(pcall(f, ...)) end
try(vector.create) try(vector.create, 1) try(vector.create, 1, 2, nil) try(vector.create, 1, "a") try(vector.create, "1", "2")
try(vector.dot, a) try(vector.dot, a, 1) try(vector.magnitude) try(vector.clamp, a, vector.one, vector.zero) try(vector.max) try(vector.max, a, 1)
try(vector.clamp, a, vector.zero, vector.create(1, -1, 1)) try(vector.lerp, a, b) try(vector.angle, a, b, 3)
try(function() return a.w end) try(function() return a + 1 end) try(function() return a < b end)
