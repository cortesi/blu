--!strict
local fs = require("fs")
do
    local fs = require("other")
    local inner: fs.Entry = { name = "a" }
    print(inner)
end
local outer: fs.Entry = { size = 1 }
return outer
