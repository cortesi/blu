
        local T = {}
        function T.__index()
        end

        local a = setmetatable({}, T)
        local p = a.prop
    