--!strict
local report = require("report")
local function render(value: report.Report): string
    return value.title .. report.render(value)
end
return { render = render }
