local owner = require("owner")
local part = owner.make({ name = "a", size = 1 })
local wrong: number = part.owner.name
return nil
