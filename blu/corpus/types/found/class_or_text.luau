--!strict
local function name(x: string | BaseClass): number
    if type(x) == "userdata" then return x.BaseField end
    return #x
end
local function wrong(x: string | BaseClass): number
    if type(x) ~= "userdata" then return x.BaseField end
    return #x
end
