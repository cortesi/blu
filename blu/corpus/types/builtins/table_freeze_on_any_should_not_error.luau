
        local function foo(): any
            return true
        end

        table.freeze(foo())
    