
        --!nonstrict

        function f()
            return 114
        end

        return function()
            return f():andThen()
        end
    