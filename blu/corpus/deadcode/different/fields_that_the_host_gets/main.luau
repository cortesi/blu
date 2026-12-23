local json = require("./json")
export type Shown = { x: number }
type Sent = { a: number, inner: Inner }
type Inner = { b: number }
type Returned = { c: number, back: (Taken) -> Given }
type Taken = { d: number }
type Given = { e: number }
type Kept = { f: number, g: number }
local function run()
    local sent: Sent = { a = 1, inner = { b = 2 } }
    json.encode({ value = sent })
    local kept: Kept = { f = 1, g = 2 }
    print(kept.f, tostring(kept))
    local shown: Shown = { x = 1 }
    print(shown)
end
local function make(): Returned
    return { c = 1, back = function(taken: Taken): Given return { e = 1 } end }
end
return { run = run, make = make }
