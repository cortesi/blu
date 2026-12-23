local a = require("./a")
local b = require("./b")
return { x = a.x, y = (b :: any).x }
