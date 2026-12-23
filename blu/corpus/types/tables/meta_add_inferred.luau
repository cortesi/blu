
        local a = {}
        setmetatable(a, {__add=function(a,b) return b end} )
        local c = a + a
    