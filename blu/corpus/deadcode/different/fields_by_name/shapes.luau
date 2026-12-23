export type Shape = { size: number, color: string, tags: { string }, draw: () -> () }
local function helper() end
local function make(): Shape
    return { size = 1, color = "red", tags = { "a" }, draw = helper }
end
return { make = make }
