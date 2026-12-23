--!strict
local a = require("a")
local lib = require("lib")
local other: lib.Item = a
local wrong: boolean = other.value
return other