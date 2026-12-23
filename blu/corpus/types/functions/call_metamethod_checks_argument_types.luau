
        type Callable = typeof(setmetatable({}, {} :: { __call: (Callable, number) -> string }))
        local f = (nil :: any) :: Callable

        local ok: string = f(1)
        local bad: string = f("wrong")
    