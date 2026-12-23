
        local function combine<T>(a: { T }): { T }
            return {}
        end

        local x: { read number }
        local z = combine(x)
    