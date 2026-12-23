
        type function foobar()
            local tys = { types.string, types.number, types.unknown, types.boolean }
            local result = types.unknown
            for _, ty in tys do
                result = types.intersectionof(result, ty)
            end
            return result
        end

        local f: foobar<>
    