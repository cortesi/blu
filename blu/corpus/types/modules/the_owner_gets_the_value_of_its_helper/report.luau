--!strict
local html = require("report/html")
export type Report = { title: string }
local count: number = html.render({ title = "" })
return { render = html.render }
