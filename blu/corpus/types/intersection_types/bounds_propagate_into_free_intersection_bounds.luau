
        local function f<T>(a: T & string): T
            return a
        end

        local b = f("hello")
        local c = f(("world" :: string))
    