
        type function tf()
            local dn = types.negationof(types.unionof(types.newfunction(), types.number))
            return types.intersectionof(types.number, types.negationof(types.unionof(dn, types.string)))
        end
        local x: tf<> = nil :: any
        print(x)
    