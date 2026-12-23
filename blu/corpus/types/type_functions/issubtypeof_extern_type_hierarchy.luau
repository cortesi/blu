
        type function issub(a, b)
            return types.singleton(a:issubtypeof(b))
        end

        local a: issub<ChildClass, BaseClass>
        local b: issub<BaseClass, ChildClass>
        local c: issub<BaseClass, BaseClass>
    