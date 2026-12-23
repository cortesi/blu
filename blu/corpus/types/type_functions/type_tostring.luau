
        type function foo(ty)
            error(tostring(ty))
        end

        type T<U> = {
            read absoluteHina: true,
            [number]: string,
            t: T<U>
        }

        local x: foo<T<vector>>
    