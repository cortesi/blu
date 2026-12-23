
        type function issub(a, b)
            return types.singleton(a:issubtypeof(b))
        end

        type Wide = { a: number, b: string }
        type Narrow = { a: number }
        type Different = { a: string }
        type TablesSubtypeInvariantly = { a: string | number }
        type ReadNum1 = { read a: number }
        type ReadNumOrStr = { read a: number | string }

        local a: issub<Wide, Narrow>
        local b: issub<Narrow, Wide>
        local c: issub<Wide, Wide>
        local d: issub<Wide, Different>
        local e: issub<Narrow, TablesSubtypeInvariantly>
        local f: issub<ReadNum1, ReadNumOrStr>
    