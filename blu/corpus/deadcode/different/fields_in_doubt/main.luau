--!strict
type Same = { a: number, b: number }
local other = require("./other")
type Seen = { c: number, d: number }
type Names = keyof<Seen>
local function run(name: Names): number
    local same: Same = { a = 1, b = 2 }
    local seen: Seen = { c = 1, d = 2 }
    return same.a + other.make().a
end
return { run = run }
