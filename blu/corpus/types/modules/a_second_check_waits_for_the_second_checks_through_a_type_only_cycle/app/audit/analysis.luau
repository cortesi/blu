local audit = require("app/audit")
local reports = require("app/report")
local function run(analysis: reports.Analysis, summary: audit.Summary?): string
    return analysis.id
end
return { run = run }
