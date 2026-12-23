
        --!strict

        function insert<T>(arr: {T}, value: T)
            return arr
        end

        local a: {number} = {}

        local b = insert(a, "five")
    