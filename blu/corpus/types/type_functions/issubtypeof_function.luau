
        type function issub(a, b)
            return types.singleton(a:issubtypeof(b))
        end

        type F1 = (number) -> string
        type F2 = (number) -> string
        type F3 = (unknown) -> string
        type F4 = (number) -> unknown

        local a: issub<F1, F2>
        local b: issub<F3, F1>
        local c: issub<F1, F3>
        local d: issub<F1, F4>
        local e: issub<F4, F1>
    