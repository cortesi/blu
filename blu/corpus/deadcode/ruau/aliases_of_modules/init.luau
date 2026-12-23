local sub = require("./sub")
local aliased = require("./aliased")
local copy = aliased

local function go(): number
    return copy.used()
end

return {
    sub = sub,
    go = go,
}
