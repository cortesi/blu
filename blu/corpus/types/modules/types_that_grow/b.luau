local a = require("a")
export type Down<T> = { next: a.Up<{ T }> }
return {}
