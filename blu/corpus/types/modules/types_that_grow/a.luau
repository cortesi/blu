local b = require("b")
export type Up<T> = { next: b.Down<{ T }> }
return {}
