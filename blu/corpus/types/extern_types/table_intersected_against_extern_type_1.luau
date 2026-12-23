
        type BIG_FRAME = {something: Frame} & Frame
        type context<O> = {_object: O}

        local big_context: context<BIG_FRAME>

        local function fn<O>(p: context<O>)
        end

        fn(big_context)
    