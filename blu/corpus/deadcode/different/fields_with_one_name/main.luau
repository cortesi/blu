type Small = { a: number, go: () -> () }
type Large = { a: number, b: number, go: () -> () }
local function unused(): Small
    return { a = 1, go = function() end }
end
local function make(): Large
    return { a = 1, b = 2, go = function() end }
end
local function run(): number
    local small: Small = make()
    return small.a
end
return { run = run }
