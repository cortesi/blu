local real = math.floor
math = { floor = real }
print(math.floor(1.5), string.len("abc"))
function print() end
print(1)
return _G.print, real(2.5)
