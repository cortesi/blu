local t = {1, 2; 3, [4] = #a}
x = (1 + 2 - 3) * 4 / 5 // 6 % 7 ^ 8 .. -y
x += 1 x -= 1 x *= 1 x /= 1 x //= 1 x %= 1 x ^= 1 x ..= 1
z = a == b or a ~= b or a < b or a <= b or a > b or a >= b
return ..., t[1], t.x
