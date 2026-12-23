local Base = require("./base")
local user = require("./user")
-- The type comes here by two ways.
local good: string = user.show(Base.new("y"))
local bad: number = user.show(Base.new("y"))
return nil
