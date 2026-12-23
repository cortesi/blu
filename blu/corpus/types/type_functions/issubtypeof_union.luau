
        type function issub(a, b)
            return types.singleton(a:issubtypeof(b))
        end

        local a: issub<number, number | string>
        local b: issub<number | string, number | string | boolean>
        local c: issub<number | string, number>
        local d: issub<number | string, number | string>
    