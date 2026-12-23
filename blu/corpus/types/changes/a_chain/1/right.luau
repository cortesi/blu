local base = require("./base")
local function name(i: base.Item): string
    return i.name
end
return { name = name }
