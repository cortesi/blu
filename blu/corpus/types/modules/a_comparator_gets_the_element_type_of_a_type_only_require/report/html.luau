--!strict
local report = require("report")
local function render(value: report.Report): string
    return value.title
end
local function sorted(items: { report.Item }): { report.Item }
    table.sort(items, function(a, b)
        return a.group .. "/" .. a.name < b.group .. "/" .. b.name
    end)
    return items
end
return { render = render, sorted = sorted }
