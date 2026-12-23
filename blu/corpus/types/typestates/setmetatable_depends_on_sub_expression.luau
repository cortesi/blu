
        type AB = setmetatable<{ foo: number }, { bar: number }>

        local function takes(tbl: AB, _: unknown): ()
        end

        local function sends(tbl: { foo: number }): ()
            takes(tbl, setmetatable(tbl, { bar = 3 }))
        end
    