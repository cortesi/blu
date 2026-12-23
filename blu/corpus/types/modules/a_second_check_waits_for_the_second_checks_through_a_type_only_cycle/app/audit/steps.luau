local analysis_runs = require("app/audit/analysis")
local audit = require("app/audit")
local operator = require("app/operator")
local completeness = require("app/review")
local drafts = require("app/review/drafts")
local report = require("app/report")
type Facts = { draft: completeness.Draft?, kind: operator.Kind?, summary: audit.Summary? }
local function facts_of(directory: string, current: { directory: string }?): Facts
    return { draft = if current then drafts.load(current.directory) else nil }
end
local function analysis_of(value: report.Analysis): string
    return analysis_runs.run(value)
end
return { facts_of = facts_of, analysis_of = analysis_of }
