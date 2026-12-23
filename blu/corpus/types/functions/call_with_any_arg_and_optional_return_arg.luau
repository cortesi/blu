
        --!strict
        local hrp : any = true
        local boo : () -> number? = (nil ::any)
        local bad : (x : number, y : number) -> () = (nil :: any)
        bad(hrp, boo())
    