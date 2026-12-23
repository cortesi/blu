
        local function bar(): ...any
            return true
        end

        table.freeze(bar())
    