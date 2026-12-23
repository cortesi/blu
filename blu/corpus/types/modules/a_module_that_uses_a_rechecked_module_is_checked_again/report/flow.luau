--!strict
local find = require("report/find")
local store = require("report/store")
local function run(): number
    return find.count(store.new())
end
return { run = run }
