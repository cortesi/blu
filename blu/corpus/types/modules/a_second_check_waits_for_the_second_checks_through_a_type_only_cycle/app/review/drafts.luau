local report = require("app/report")
local review = require("app/review")
local function load(directory: string): review.Draft?
    local analysis: report.Analysis = { plan = { kind = "a" }, id = directory }
    return { analysis = analysis }
end
return { load = load }
