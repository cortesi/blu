--!strict
do
    local fs = require("fs")
    print(fs)
end
local x: fs.Entry? = nil
local function f()
    local other = require("other")
    print(other)
end
local y: other.Entry? = nil
f()
return { x, y }
