local beta = require("library/b")
local alpha = require("library/a")
export type First = alpha.A
export type Second = beta.B
export type Module = { run: (first: First, second: Second) -> () }
return {} :: Module
