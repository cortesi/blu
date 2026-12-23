
        local function combine<T>(a: { T }, b: { T }): { T }
            return {}
        end

        local x: { read number }
        local y: { read boolean }
        local z = combine(x, y)
    