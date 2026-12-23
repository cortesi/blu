
        function a(b)
            if true then return b end
            while false do
                b = a(b)
            end

            if true then return b end
        end
    