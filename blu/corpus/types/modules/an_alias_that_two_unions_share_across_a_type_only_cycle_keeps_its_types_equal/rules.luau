--!strict
local reads = require("reads")
export type Stored = { behavior: "life", seconds: number } | Other
export type Given = { behavior: "life", units: number } | Other
export type Other = { behavior: "x" }
export type Ruleset = { kind: "ruleset", reads: reads.Reads }
return {}
