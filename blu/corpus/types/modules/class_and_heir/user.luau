local Base = require("./base")
local thing = Base.new("x")
local text: string = thing:greet(2)
local wrong: number = thing:greet(2)
thing:greet("2")
thing.missing = 1
local function show(b: Base.Base): string
    return b.name
end
show(thing)
show({ name = "not one" })
return { show = show }
