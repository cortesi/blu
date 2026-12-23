
        type alias = {}
        type function meow()
            return types.singleton(alias :: any)
        end

        type test = meow<>
    