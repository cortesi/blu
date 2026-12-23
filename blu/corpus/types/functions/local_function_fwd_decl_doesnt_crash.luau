
        local foo

        local function bar()
            foo()
        end

        function foo()
        end

        bar()
    