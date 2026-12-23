
        type Foo<T> = typeof(function(x) return x end)
        local foo: Foo<number>
    