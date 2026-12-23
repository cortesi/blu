local shapes = require("./shapes")
local a: shapes.Pair<number> = { first = 1, second = 2 }
local b: shapes.Pair<number> = { first = 1, second = "2" }
local c: shapes.Pair<number, string> = { first = 1, second = "2" }
local d: shapes.Call<string, number, boolean> = function(n, b) return tostring(n) end
local e: number = d(1, true)
local tree: shapes.Tree<number> = shapes.leaf(1)
local f: string = tree.kids[1].value
local g: shapes.Shown<string> = { inner = { hidden = 1 } }
local h: shapes.Hidden<string> = nil :: any
local i: shapes.Tree = nil :: any
export type More<T> = shapes.Tree<{ T }>
return tree
