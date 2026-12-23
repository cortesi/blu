--!strict
local function f()
    local fs = require("fs")
    local x: fs.Entry = { size = 1 }
    return x
end
return f()
