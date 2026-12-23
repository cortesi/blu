local node = require("node")
export type Edge<T> = { from: node.Node<T>, to: node.Node<T>, label: string }
return {}
