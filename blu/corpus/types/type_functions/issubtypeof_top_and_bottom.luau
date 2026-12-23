
        type function issub(a, b)
            return types.singleton(a:issubtypeof(b))
        end

        local a: issub<never, number>
        local b: issub<never, string>
        local c: issub<never, never>
        local d: issub<number, unknown>
        local e: issub<string, unknown>
        local f: issub<unknown, unknown>
        local g: issub<never, unknown>
        local h: issub<unknown, number>
        local i: issub<number, never>
    