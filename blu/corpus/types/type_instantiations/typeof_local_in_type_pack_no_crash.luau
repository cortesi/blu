
        local t = {}
        function t:f<T...>() end

        local x = 5

        t:f<<(string, typeof(x))>>()
    