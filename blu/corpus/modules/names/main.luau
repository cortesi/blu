-- Every way to write a name leads to one module, which runs once.
local a = require("lib/a")
print(a.name, a == require("lib/a.luau"), a == require("./lib/a"), a == require("lib/deep/../a"), a == require("lib\\a"), a == require("lib//a.lua"))
print(a.beside.name, a.below.name, a.below.above == a.beside, a.below.top)
print(require("lib/nothing"), require("lib/nil"), require("lib/false"), require("lib/many"))
print(require("@tools").name, require("@tools") == require("lib/tools"))
