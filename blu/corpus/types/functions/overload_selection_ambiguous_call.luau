
        local f: ((number | string) -> "one") & ((number | boolean) -> "two")
        local g = f(42)
    