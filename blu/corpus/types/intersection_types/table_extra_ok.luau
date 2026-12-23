
        type A={a:number}
        type B={b:string}

        local function f(t: A & B): A
            return t
        end
    