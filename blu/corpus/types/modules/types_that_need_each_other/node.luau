local edge = require("edge")
export type Node<T> = { value: T, edges: { edge.Edge<T> } }
local function first(n: Node<number>): Node<number>
    return n.edges[1].to
end
local function wrong(n: Node<number>): string
    return n.edges[1].to.edges[1].to.value
end
return { first = first }
