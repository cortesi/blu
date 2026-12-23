
        type Callable = typeof(setmetatable({}, {} :: { __call: (Callable, ...number) -> () }))
        local f = (nil :: any) :: Callable

        f("a", 2, "b")
    