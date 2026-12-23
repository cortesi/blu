--!strict
local html = require("report/html")
export type Report = { title: string }
export type Item = { group: string, name: string }
return { render = html.render }
