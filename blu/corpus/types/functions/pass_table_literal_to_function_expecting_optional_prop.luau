
        type T = {prop: number?}

        function f(t: T) end

        f({prop=5})
        f({})
    