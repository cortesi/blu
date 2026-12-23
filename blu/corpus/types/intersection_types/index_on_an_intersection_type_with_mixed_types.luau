
        type A = {x: number}
        type B = {x: string}

        local function f(t: A & B)
            return t.x
        end
    