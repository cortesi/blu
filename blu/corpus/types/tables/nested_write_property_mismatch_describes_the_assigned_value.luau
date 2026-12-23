
        type A = { write outer: { read inner: number } }
        type B = { write outer: { read inner: string } }
        local a: A
        local b: B = a
    