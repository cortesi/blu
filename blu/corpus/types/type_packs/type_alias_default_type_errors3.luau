
        type Y<T = string, U... = ...string> = { a: (T) -> U... }
        local a: Y<...number>
    