local helper = require("./helper")
local function public_fn()
    return helper.used()
end
local function undeclared_fn()
    return helper.only_for_undeclared()
end
return { public_fn = public_fn, undeclared_fn = undeclared_fn }
