--!strict
if math.random() > 0.5 then
    local fs = require("fs")
    local x: fs.Entry? = nil
    print(x)
else
    local other = require("other")
    local y: other.Entry = { size = 1 }
    print(y)
end
return nil
