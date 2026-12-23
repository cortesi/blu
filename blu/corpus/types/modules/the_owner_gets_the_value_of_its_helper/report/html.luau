--!strict
local report = require("report")
local function render(value: report.Report): string
    return value.title
end
return { render = render }
