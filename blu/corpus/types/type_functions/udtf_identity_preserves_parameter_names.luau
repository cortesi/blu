
type function identity(t)
    return t
end

type baz = string
type foo = (foo: number, bar: baz) -> baz
type bar = identity<foo>
    