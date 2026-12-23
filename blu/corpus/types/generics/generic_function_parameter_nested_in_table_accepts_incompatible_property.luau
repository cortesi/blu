
        local function call<T>(fn: ({ prop: T }) -> ())
            fn({ prop = nil })
        end

        call(function(tbl: { prop: number })
        end)
    