local kind = type
print(kind)
local t = { type = 1, print = 2, [next] = 3 }
while true do
    continue, a = 1, 2
    continue = 5
    continue()
    continue
end
