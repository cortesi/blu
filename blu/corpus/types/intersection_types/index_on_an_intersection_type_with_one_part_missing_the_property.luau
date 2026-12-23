
        type A = {x: number}
        type B = {}

        local function f(t: A & B)
            return t.x
        end
    