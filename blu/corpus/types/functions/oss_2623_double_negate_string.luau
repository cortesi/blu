
        type function negate(ty)
            return types.negationof(ty)
        end

        type Foo = { tag: negate<negate<"str">> }

        local node: Foo = { tag = "str" }
    