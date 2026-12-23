
        function f<T>(...: T...)
            return ...
        end

        function g<T...>(a: T)
            return a
        end
    