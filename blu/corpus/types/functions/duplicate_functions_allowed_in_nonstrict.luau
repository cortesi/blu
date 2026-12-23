
        --!nonstrict
        function foo() end

        function foo() end

        function bar()
            local function foo() end
        end
    