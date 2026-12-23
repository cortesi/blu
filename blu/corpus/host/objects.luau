-- A script holds a host's object, and the host does the work.
local a, b = doors.open(), doors.open()
print(a, b, type(a), typeof(a), getmetatable(a))
print(a:knock(), a:knock(3), a.number, b.number, a.nothing)
print(a == b, a == doors.door(1), rawequal(a, doors.door(1)), a:fits(doors.key(1)), b:fits(doors.key(1)))
print(typeof(doors.key(5)), string.match(tostring(doors.key(5)), "^Key: 0x") ~= nil, doors.key(5).code)

local names = {[a] = "first", [b] = "second"}
print(names[doors.door(1)], names[doors.door(2)], names[doors.door(3)])

print(pcall(a.knock, "door"))
print(pcall(a.knock))
print(pcall(a.knock, doors.key(1)))
print(pcall(function() return a:knock("x") end))
print(pcall(function() return a:knock(1, 2) end))
print(pcall(function() return a:fits(b) end))
print(pcall(function() a.number = 5 end))
print(pcall(function() return a:slam() end))
print(pcall(function() return a + 1 end))
print(pcall(function() return #a end))
print(pcall(setmetatable, a, {}))
print(pcall(function() doors.open = nil end))

kept = a
names, b = nil, nil
for i = 1, 3 do doors.open() end
