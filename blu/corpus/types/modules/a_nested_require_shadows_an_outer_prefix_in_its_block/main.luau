--!strict
local fs = require("fs")
do
    local fs = require("other")
    local inner: fs.Entry = { size = 1 }
    print(inner)
end
local outer: fs.Entry = { name = "a" }
return outer
