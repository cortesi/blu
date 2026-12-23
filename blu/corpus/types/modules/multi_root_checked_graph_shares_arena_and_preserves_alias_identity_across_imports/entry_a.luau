--!strict
local shared = require("shared")
local function run(maybe: shared.Session?): string?
    if maybe then
        maybe:close()
        return maybe.id
    end
    return nil
end
return { run = run }
