--!strict
local html = require("report/html")
export type Report = { title: string }
local valid: html.Wrapped<number> = { report = { title = 123 }, extra = 1 }
return { render = html.render, valid = valid }
