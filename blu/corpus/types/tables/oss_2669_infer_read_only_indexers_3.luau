
        local function combine<T>(a: { T }, b: { T }): { read T }
            return {}
        end

        local x: { number }
        local y: { boolean }
        local z = combine(x, y)
    