
        local Obj = {}

        local function g(): number
            return 42
        end

        local val: typeof(Obj.Foo.Bar) = g()

        Obj.Foo = {}
        Obj.Foo.Bar = 42
    