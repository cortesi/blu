local Cls = {}
Cls.__index = Cls
function Cls.new()
    return setmetatable({}, Cls)
end
function Cls:method_on_instance()
    return 1
end
return Cls
