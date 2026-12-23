local shapes = require("./shapes")
type Two = { size: number, spare: number, sold: number }
type Other = { size: number }
local function run(): number
    local two: Two = { size = 1, spare = 2, sold = 3 }
    two.spare = 5
    two.sold += 1
    local other: Other = shapes.make()
    return other.size
end
return { run = run }
