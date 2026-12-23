
--!strict
local proc = require("core/proc")
local observed = proc.get({ name = "loggy" })
local present = observed ~= nil
