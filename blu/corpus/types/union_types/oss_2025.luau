
        type a = { property: string }

        local foo: {a} = {}
        local bar: any = {}

        local baz: a? = bar.test

        table.insert(foo, bar)
    