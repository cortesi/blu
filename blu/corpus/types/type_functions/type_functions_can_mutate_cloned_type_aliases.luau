
        type myType = { woof: string }

        type function create_table_with_key()
            local tbl = types.copy(myType)
            tbl:setproperty(types.singleton "key", types.optional(types.number))
            return tbl
        end
        local my_tbl: create_table_with_key<> = { key = 123, woof = "woof" }
    