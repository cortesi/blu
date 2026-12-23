local here = require("host/places")
local spot: here.Spot = here.spot()
local label: string = spot.name
local far: Spot_2 = distance(spot)
return label, far["how far"], here["1st"](), move({name = "x", ["how far"] = 3})
