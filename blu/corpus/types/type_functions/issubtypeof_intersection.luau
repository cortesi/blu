
        type function issub(a, b)
            return types.singleton(a:issubtypeof(b))
        end

        type A = { a: number }
        type B = { b: string }

        local a: issub<A & B, A>
        local b: issub<A & B, B>
        local c: issub<A, A & B>
    