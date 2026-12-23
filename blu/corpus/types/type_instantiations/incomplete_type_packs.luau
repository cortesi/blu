
            local f: <A, T...>() -> (A, T...) = nil :: any
            local correct: string, b: number, c: boolean = f<<string>>()
            local incorrect: number, b: number, c: boolean = f<<string>>()
        