
        type function issub(a, b)
            return types.singleton(a:issubtypeof(b))
        end

        local a: issub<any, number>
        local b: issub<number, any>
        local c: issub<any, any>
        -- This is a special case: any <: unknown
        local d: issub<any, unknown>
    