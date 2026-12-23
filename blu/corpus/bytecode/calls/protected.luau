local function f(a, ...)
    local ok, message = pcall(a, 1, ...)
    local fine = pcall(function() a() end)
    xpcall(a, print, 1)
    pcall()
    return pcall(a)
end
