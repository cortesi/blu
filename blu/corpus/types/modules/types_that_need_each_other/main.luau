local node = require("node")
local edge = require("edge")
local n: node.Node<number> = { value = 1, edges = {} }
local e: edge.Edge<number> = { from = n, to = n, label = "" }
table.insert(n.edges, e)
local wrong: edge.Edge<string> = { from = n, to = n, label = "" }
return node.first(n)
