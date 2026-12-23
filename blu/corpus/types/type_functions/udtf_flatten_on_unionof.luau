
        type function foobar()
            local tys = { types.string, types.number, types.never, types.boolean, types.singleton(nil) }
            local result = types.never
            for _, ty in tys do
                result = types.unionof(result, ty)
            end
            return result
        end
        -- forcing an error here to check the exact type of the union
        local function ok(idx: foobar<>): never return idx end
    