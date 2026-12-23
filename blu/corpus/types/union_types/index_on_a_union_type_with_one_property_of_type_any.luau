
        type A = {x: number}
        type B = {x: any}

        function f(t: A | B)
            return t.x
        end
    