print("this must not run")
local shapes = require("./lib/shapes")
local square = shapes.new("square")
return square.corners
