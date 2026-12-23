
        local set: <K, V>({ [K | number]: V | string }) -> V

        local t = {hello = "world"}
        set(t)

        local k, v = next(t)

    