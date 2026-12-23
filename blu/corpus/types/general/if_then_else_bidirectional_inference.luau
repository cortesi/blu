
        type foo = {
            bar: (() -> string)?,
        }
        local qux: foo = if false then {} else 10
    