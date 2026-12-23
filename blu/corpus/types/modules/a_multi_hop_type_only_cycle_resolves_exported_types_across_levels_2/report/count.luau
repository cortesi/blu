--!strict
local store = require("report/store")
local function by_group(value: store.Store): { [string]: number }
    local items = table.clone(value.items)
    table.sort(items, function(left, right)
        return left.name < right.name
    end)
    local counts: { [string]: number } = {}
    for _, item in items do
        local bad: number = item.group
counts[item.group] = bad
    end
    return counts
end
return { by_group = by_group }
