local m = require("./m")
local direct = require("./direct").picked
local function run()
    local a = m["by_key"]
    local b = m:by_method()
    return a + b + direct
end
return { run = run }
