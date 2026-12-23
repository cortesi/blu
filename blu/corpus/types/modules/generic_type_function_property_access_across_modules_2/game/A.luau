
        --!strict

        const Example = {}

        type function notUnion(ty: type)
            assert(not ty:is("union"))
            return ty
        end

        function Example.Set<T>(self: Example, something: notUnion<T>)
        end

        type Example = typeof(Example)


        return Example
    