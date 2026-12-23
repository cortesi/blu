
        type Foo<T> = {}
        export type Export<T> = {Foo<Foo<T>>}
    