
        type function foobar()
            return types.intersectionof(types.unknown, types.string)
        end
        -- forcing an error here to check the exact type of the union
        local function ok(idx: foobar<>): never return idx end
    