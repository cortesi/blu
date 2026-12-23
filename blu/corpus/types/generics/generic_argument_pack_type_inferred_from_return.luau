
        function test2(a: number)
            return "hello"
        end

        function wrapper<A...>(f: (number) -> A..., ...: A...)
        end

        wrapper(test2, 1)
    