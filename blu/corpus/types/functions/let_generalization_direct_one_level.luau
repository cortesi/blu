
        local tbl = {
            Func = function(x, y)
                return x * y
            end
        }
        local result1 = tbl.Func(42, 13)
        local result2 = tbl.Func(42, vector.create(1, 2, 3))
    