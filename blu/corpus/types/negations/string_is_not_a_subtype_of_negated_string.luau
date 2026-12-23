
        function foo(arg: string & Not<"hello">) end
        local a: string
        foo(a)
    