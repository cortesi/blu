
        function onerror() end
        function foo() end
        xpcall(foo, onerror)
    