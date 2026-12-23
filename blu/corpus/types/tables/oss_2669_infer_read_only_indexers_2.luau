
        local function combine<T>(a: { T }): { read T }
            return {}
        end

        local x: { number }
        local z = combine(x)
    