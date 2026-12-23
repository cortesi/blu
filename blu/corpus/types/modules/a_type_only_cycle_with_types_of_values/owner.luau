local part = require("part")
local template = { name = "x", size = 1 }
export type Owner = typeof(template)
return { make = part.make }
