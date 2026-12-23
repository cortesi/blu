local width = 4
local area = width * width + 2 ^ 3
print(area, width // 3, -7 % width, width > 3, "a" < "b", not width, 1 == 1.0)
local limits = { low = 1, high = 9 }
return limits.low, limits.high, limits.high - limits.low
