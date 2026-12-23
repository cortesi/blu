
        function bar(): ...any end

        local a
        for b in bar() do
            a = b
        end
    