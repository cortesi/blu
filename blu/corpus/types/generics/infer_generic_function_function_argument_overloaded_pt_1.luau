
        local g12: (<T>(T, (T) -> T) -> T) & (<T>(T, T, (T, T) -> T) -> T)

        local a = g12(1, function(x) return x + x end)
        local b = g12(1, 2, function(x, y) return x + y end)
    