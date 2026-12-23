-- type-only requires
local Types = require("types")
local Used = require("used")
local Unused = require("unused")
local value: Types.Thing = Used.make() :: Used.Thing
return value
