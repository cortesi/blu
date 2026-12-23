
        type function foobar()
            return types.unionof(types.string, types.never)
        end
        -- forcing an error here to check the exact type of the union
        local function ok(idx: foobar<>): never return idx end
    