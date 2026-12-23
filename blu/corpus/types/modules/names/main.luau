local one = require("./lib/one")
local grouped = (require("lib/two"))
local name = "lib/one"
local constant = require(name)
local again = name
local twice = require((again))
local changing = "lib/one"
changing = "lib/two"
local unknown = require(changing)
type Two = typeof(require("lib/two.luau"))
local a: number = one.up
local b: string = one.near
local c: string = grouped
local d: number = constant.near
local e: number = twice.near
local f: Two = "no"
return unknown
