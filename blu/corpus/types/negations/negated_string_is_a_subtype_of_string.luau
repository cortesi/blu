
        function foo(arg: string) end
        local a: string & Not<"Hello">
        foo(a)
    