
        local f: ({ (number, ...string) -> () }) -> () = nil :: any
        f(
            {
                function (alpha, beta, gamma)
                    print(alpha, beta, gamma)
                end
            }
        )
    