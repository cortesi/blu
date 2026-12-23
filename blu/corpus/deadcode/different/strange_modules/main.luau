local early = require("./early")
local host = require("./host")
local loop_a = require("./loop_a")
return { x = early.x, y = host.x, z = loop_a.x }
