--!strict
local t: {} = { x = 1 }
for k, v in t do
    print(k, v)
    local n = k + 1
end
