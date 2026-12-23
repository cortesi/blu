
        local a, b = function(x) return x end, function(y) return y end
        local r1 = a(42)
        local r2 = a("hello")
        local r3 = b(3.14)
        local r4 = b("world")
    