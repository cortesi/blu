--!strict
local report = require("report")
local store = require("report/store")
local function count(value: store.Store, reason: report.Reason?): number
    return #value.items
end
return { count = count }
