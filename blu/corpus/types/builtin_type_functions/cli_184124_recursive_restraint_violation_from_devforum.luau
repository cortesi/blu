
        type TypeA<A... = ()> = { Func: (self: TypeA<A...>, func: (A...) -> ()) -> () }
        type TypeB<A = any> = { Value: TypeA<TypeB<A>> }
        local value = {} :: TypeB
    