
        local function bar(): ...string
            return
        end

        table.freeze(bar())
    