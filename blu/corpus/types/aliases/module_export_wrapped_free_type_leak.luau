
function get()
    return {a = 1, b = function(obj) return true end}
end

export type f = typeof(get())
    