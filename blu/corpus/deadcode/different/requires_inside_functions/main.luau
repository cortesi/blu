local function live()
    local a = require("./a")
    local b = (require("./b") :: any)
    return a.x + b.x
end
local function dead() return require("./c").x end
return { live = live }
