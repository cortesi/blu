local shapes = require("./lib/shapes")
local square: shapes.Shape = shapes.new("square", 4)
print(square.name)
return square.sides
