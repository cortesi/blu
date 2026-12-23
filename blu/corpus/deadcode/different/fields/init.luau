local impl_mod = require("./worker")
local function run(): number
    local h = impl_mod.open()
    return h:live_method()
end
return { run = run }
