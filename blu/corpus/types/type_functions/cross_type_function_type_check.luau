
        type function foo(x: number)
            return x + 2
        end

        type function bar(ty: type)
            return if foo(ty.tag) == 1 then types.any else types.boolean
        end
    