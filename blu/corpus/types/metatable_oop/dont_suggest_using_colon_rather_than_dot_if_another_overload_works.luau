
        type T = {method: ((T, number) -> number) & ((number) -> number)}
        local T: T

        T.method(4)
    