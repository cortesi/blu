
        local function foo(
            t: { [string]: number } | { [number]: number }
        )
            return t[true]
        end
    