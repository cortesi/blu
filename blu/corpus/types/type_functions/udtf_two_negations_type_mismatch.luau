
        type function negate(ty)
            return types.negationof(ty)
        end

        local value: negate<number>
        local a: negate<string> = value
    