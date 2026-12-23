
        local x = nil

        function f()
            print(x)
            x = "five"
        end

        x = 5
        f()
    