--!strict
local report = require("report")
local function render(value: report.Report): string
    local count: number = value.title
return value.title
end
return { render = render }
