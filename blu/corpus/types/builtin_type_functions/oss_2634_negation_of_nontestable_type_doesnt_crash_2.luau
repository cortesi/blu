
        type function mknot()
            return types.negationof(types.unionof(types.newfunction(), types.number))
        end
        local f = function(a: mknot<>)
            return (a == 5)
        end
        return f
    