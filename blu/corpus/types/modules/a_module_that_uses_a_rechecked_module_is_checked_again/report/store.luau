--!strict
local types = require("report/types")
export type Store = { items: { types.Item } }
local function new(): Store
    return { items = {} }
end
return { new = new }
