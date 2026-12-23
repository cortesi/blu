
        local g12: (<T>(T, (T) -> T) -> T) & (<T>(T, T, (T, T) -> T) -> T)

        local a = g12({x=1}, function(x) return {x=-x.x} end)
        local b = g12({x=1}, {x=2}, function(x, y) return {x=x.x + y.x} end)
    