--!strict
local rules = require("rules")
export type Reads = {
    rule: (self: Reads) -> rules.Stored,
    test: (self: Reads, test: rules.Given) -> number,
}
return {}
