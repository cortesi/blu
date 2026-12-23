--!strict
local report = require("report")
local function render(wrapped: report.Wrap<string>): string
    return wrapped.value
end
return { render = render }
