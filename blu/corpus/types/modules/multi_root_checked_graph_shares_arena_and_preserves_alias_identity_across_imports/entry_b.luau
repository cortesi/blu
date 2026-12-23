--!strict
local shared = require("shared")
local function inspect(value: shared.Session | number): string
    if type(value) == "table" then
        return value.id
    end
    return tostring(value)
end
return { inspect = inspect }
