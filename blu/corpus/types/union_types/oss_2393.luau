
        --!strict

        type Example<T> = {
            foo: () -> T,
            bar: (T?) -> ()
        }

        local ex = {} :: Example<string>

        local function process<T>(ref: Example<T>)
            return ref
        end

        process(ex)
    