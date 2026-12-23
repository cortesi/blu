
        local function id(x)
            return x
        end

        local function f(g)
            local x = id(g())
            local r = if x then x else nil
            return r
        end
    