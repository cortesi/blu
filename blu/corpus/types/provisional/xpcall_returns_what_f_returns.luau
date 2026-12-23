
        local a, b, c = xpcall(function() return 1, "foo" end, function() return "foo", 1 end)
    