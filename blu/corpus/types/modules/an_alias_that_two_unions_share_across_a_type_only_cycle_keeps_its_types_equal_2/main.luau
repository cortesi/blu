--!strict
local reads = require("reads")
local rules = require("rules")
local function reads_of(found: rules.Ruleset): reads.Reads
    return found.reads
end
return reads_of
