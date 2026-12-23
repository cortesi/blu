-- A function that only calls methods of `s` takes a string.
local function shout(s)
    return s:upper() .. s:sub(1, 1)
end
print(shout("a"))

-- What one stack holds says nothing of another.
local Stack = {}
Stack.__index = Stack
function Stack.new()
    return setmetatable({ items = {} }, Stack)
end
function Stack:push(v)
    self.items[1] = v
end
local numbers = Stack.new()
numbers:push(1)
local texts = Stack.new()
texts:push("two")

-- What's tested can be left out.
local function show(t)
    if t then
        print(t.x)
    end
end
show()
