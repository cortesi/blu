
        type A = (number | boolean) -> number

        local function foo(f: A)
            f(5)
            f(true)
        end
    