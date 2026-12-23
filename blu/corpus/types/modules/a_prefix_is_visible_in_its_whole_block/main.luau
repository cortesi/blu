--!strict
local function f()
    local x: fs.Entry? = nil
    local fs = require("fs")
    print(fs)
    return x
end
return f()
