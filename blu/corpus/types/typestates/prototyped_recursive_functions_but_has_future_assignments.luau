
        local f
        function f()
            if math.random() > 0.5 then
                f()
            end
        end
        f = 5
    