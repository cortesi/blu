local owner = require("owner")
export type Part = { owner: owner.Owner }
local function make(o: owner.Owner): Part
    local wrong: number = o.name
    return { owner = o }
end
return { make = make }
