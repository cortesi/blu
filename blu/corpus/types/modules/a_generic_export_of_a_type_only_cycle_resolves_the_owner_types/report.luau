--!strict
local html = require("report/html")
export type Report = { title: string }
local valid: html.Wrapped<number> = { report = { title = "ok" }, extra = 1 }
return { render = html.render, valid = valid }
