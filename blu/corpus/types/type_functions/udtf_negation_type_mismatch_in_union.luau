
        type function negate(ty)
            return types.negationof(ty)
        end

        local value: number | string
        local a: negate<number> = value
    