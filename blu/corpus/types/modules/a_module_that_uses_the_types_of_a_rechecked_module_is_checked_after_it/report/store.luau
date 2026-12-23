--!strict
local report = require("report")
local types = require("report/types")
export type Store = { items: { types.Item }, reason: report.Reason? }
local function new(): Store
    return { items = {} }
end
return { new = new }
