
        type function foo(ty: type)
            if ty:is("nil") then
                return ty
            else
                error('oh no')
            end
        end

        type function bar(ty)
            assert(not pcall(foo, ty))
            assert(not xpcall(foo, function(e) return e end, ty))
            return types.unionof(ty, types.singleton(nil))
        end

        local x: bar<number> = 5
    