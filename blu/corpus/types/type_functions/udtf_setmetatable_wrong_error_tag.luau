
        type function foo()
            local t = types.newtable()
            t:setmetatable(types.number)
            return t
        end

        local x: foo<> = nil
    