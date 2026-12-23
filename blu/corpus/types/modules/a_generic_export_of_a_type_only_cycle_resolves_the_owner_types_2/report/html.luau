--!strict
local report = require("report")
export type Wrapped<T> = { report: report.Report, extra: T }
local function render(value: report.Report): string
    return value.title
end
return { render = render }
