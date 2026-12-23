--!strict
local store = require("report/store")
local types = require("report/types")
local function count(value: store.Store, item: types.Item?): number
    return #value.items
end
return { count = count }
