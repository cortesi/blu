local worker = require("./worker")
local function run(name: string): number
    local h = worker.open(name)
    return h:live_method()
end
return { run = run }
