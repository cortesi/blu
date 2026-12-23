local main = require("./main")
local a: number = main.value
local b: main.More<string> = { value = { "a" }, kids = { { value = { 1 }, kids = {} } } }
return nil
