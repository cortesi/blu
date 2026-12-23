
        local a: any
        type Foobar = typeof(assert(a))

        type function oopsie()
            local _ = Foobar
            return types.unionof(types.number, types.string)
        end

        type Hmm = oopsie<>
    