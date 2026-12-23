local function f(a, t, ...)
    a()
    a(1, t)
    a(a(1), a(2))
    a(1, a(2))
    a(...)
    a((...))
    t:m(1, a())
    t.x.y:m()
    a "text"
    a { 1 }
    local x = a(1)(2)
    ;(function() end)()
end
