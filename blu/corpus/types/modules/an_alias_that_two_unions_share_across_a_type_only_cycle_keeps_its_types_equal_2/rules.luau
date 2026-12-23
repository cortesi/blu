--!strict
local reads = require("reads")
export type Stored = { behavior: "life", seconds: number } | Other
export type Given = { behavior: "life", units: number } | Other
export type Other = { behavior: "x" }
export type Ruleset = { kind: "ruleset", reads: {
    rule: (self: reads.Reads) -> Stored,
    test: (self: reads.Reads, test: Stored) -> number,
} }
return {}
