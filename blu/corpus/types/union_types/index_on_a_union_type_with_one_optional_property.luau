
        type A = {x: number}
        type B = {x: number?}

        function f(t: A | B)
            return t.x
        end
    