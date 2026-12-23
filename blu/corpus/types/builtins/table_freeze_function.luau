
        local function foo(f: () -> ())
            table.freeze(f())
        end
    