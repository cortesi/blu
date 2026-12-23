--!strict
local store = require("report/store")
export type Item = { group: string, name: string }
return { by_group = store.by_group }
