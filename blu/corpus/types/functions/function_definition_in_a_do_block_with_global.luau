
        function f() print("a") end
        do
            function f()
                print("b")
            end
        end
        f()
    