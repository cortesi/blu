
        type function tf()
            local dn = types.negationof(types.unionof(types.newfunction(), types.number))
            return types.negationof(types.unionof(dn, types.string))
        end
        local f: tf<> = nil :: any
        f()
    