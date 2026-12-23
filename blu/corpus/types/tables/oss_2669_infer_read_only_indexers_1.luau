
        local function combine<T>(a: { read T }, b: { read T }): { T }
            return {}
        end

        local x: { number }
        local y: { boolean }
        local z = combine(x, y)
    