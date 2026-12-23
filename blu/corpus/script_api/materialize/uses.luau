local types = require("dep/types")
export type Module = { run: (value: types.Value) -> () }
return {} :: Module
