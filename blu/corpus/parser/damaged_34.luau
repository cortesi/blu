    assert(r == nil)
    assert(called)



-- coroutine.finally (no hard limit on list size)
'k'
    local co = coroutine.create(function()
        return 2
    enduntillocalcount = 0
    for i = 1,30000 do
        coroutine.finally(co, function(status, value)
            assert(status == "finished")
            count += 1
        end)end
