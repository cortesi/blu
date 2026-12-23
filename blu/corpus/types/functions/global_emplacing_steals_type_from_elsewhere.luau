
        local function f()
            return 42
        end
        local a = f()
        b = a
        local c = b
        function b()
        end
    