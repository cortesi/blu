--!strict
local count = require("report/count")
local store = require("report/store")
local function run(): number
    return count.count(store.new())
end
return { run = run }
