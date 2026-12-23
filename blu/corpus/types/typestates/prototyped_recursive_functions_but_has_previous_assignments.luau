
        local f
        f = 5
        function f()
            if math.random() > 0.5 then
                f()
            end
        end
    