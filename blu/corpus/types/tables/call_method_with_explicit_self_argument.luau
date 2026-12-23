
        local T = {}
        T.x = 0

        function T:method()
            return self.x
        end

        local a = T.method(T)
    