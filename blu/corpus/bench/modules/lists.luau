--!strict
local lists = {}
function lists.map<T, U>(of: { T }, f: (T) -> U): { U }
    local out: { U } = {}
    for i, v in of do out[i] = f(v) end
    return out
end
function lists.sum(of: { number }): number
    local total = 0
    for _, v in of do total += v end
    return total
end
return lists
