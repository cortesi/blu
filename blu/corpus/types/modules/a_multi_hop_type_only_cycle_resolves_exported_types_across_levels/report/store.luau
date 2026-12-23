--!strict
local types = require("report/types")
local count = require("report/count")
export type Store = { items: { types.Item } }
return { by_group = count.by_group }
