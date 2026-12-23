print("this must not run")
local shapes = require("./lib/shapes")
return shapes.new("square", "4").sides
