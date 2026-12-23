--!strict
local flow = require("report/flow")
export type Reason = "one" | "two"
return { run = flow.run }
