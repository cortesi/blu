
        declare extern type Foo with
            X: (number) -> string
        end

        declare Foo: {
            new: () -> Foo
        }
    