--!strict
-- What its type doesn't say can still be there.
local function names(t: {}): {string}
    local out = {}
    for k in t do table.insert(out, k) end
    for k, v in pairs(t) do print(k, v) end
    for k, v in next, t do print(k, v) end
    return out
end
print(#names({x = 1}))
