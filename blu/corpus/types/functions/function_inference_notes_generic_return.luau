
        local function get(model)
            model:Find("leg")
        end

        type T = { read Find: (T, string) -> number }

        type U = { read Find: (U, string) -> boolean }

        local t: T
        local u: U

        get(t)
        get(u)
    