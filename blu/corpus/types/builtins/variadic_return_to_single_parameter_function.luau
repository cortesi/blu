
        local function bar(): ...string
            return
        end

        local function foo(x: string)
            print(x) -- nil
        end

        foo(bar())
    