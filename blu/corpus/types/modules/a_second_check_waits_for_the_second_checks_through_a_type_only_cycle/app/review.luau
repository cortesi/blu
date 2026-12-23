do local _ = require("app/review/drafts") end
local report = require("app/report")
export type Draft = { analysis: report.Analysis }
return {}
