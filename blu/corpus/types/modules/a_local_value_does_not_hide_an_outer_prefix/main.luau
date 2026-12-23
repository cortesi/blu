--!strict
local fs = require("fs")
do
    local fs = 5
    local x: fs.Entry = { name = "a" }
    print(fs, x)
end
return nil
