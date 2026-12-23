
        --!strict
        function f(s)
            print(s)
            return f
        end

        f("foo")("bar")
    