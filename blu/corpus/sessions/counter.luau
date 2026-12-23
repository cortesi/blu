-- Returns a function for the host to call later. It remembers its count.
local count = 0
return function(by)
    count += by
    if count > 10 then error("too many: " .. count) end
    return count
end
