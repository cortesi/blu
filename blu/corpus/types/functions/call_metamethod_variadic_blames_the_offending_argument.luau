
        type Callable = typeof(setmetatable({}, {} :: { __call: (Callable, ...number) -> () }))
        local f = (nil :: any) :: Callable

        f(1, "wrong", 3)
    