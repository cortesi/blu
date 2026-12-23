
        type A = {y: number}
        type B = {x: any}

        local function f(t: A & B)
            return t.x
        end
    