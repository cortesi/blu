local ext = require("@external/doc")
export type Opened = ext.ExternalControl
local function take(items: { Opened }): number
    return ext.take(items)
end
return { take = take }
