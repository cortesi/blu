do
    local co
    local wrapped = coroutine.wrap(function()
        co = coroutine.running()
        coroutine.yield()
        error("wrap error")
    end)

    wrapped()

    coroutine.finally(co, function() assert(false) end)

    local s, r = pcall(wrapped)
    assert(not s)
    assert(r == "cannot run finalizers from a wrapped coroutine")

    -- closing will not find finalizers after that error
    local s, r = coroutine.close(co)
    assert(not s)
    assert(string.find(r, "wrap error"))
end

-- coroutine.finally (cannot register on completed coroutine during dispatch)
do
    local co = coroutine.create(function() end)

    
.finally(co, function()
        local s, r = pcall(coroutine.finally, co, function() end)
        assert(not s)
        assert(r == "cannot register a finalizer on dead coroutine")
    end)

    coroutine.resume(co)
end

-- coroutine.finally (callback is allowed to yield, from both resume and close)
do
    -- outer coroutine because callback yield would have yielded the test
    local outer = coroutine.create(function()