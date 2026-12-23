--!strict
local report = require("report")
local function render(wrapped: report.Wrap<string>): string
    local bad: number = wrapped.value
return wrapped.value
end
return { render = render }
