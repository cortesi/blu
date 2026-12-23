local a = require("a")
export type A = { next: a.A? }
local x: a.A = { next = { next = 1 } }
return x