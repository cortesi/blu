
        --!strict

        function f(a, b)
            a:g(b or {})
            a:g(b)
        end
    