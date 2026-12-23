
function get()
    return function(obj) return true end
end

export type f = typeof(get())
    