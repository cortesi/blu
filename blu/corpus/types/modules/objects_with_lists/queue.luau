local Queue = {}
Queue.__index = Queue
Queue.all = {}
function Queue.new()
    return setmetatable({ items = {}, shared = Queue.all }, Queue)
end
local function plain()
    return { items = {} }
end
local function keep(x)
    return { kept = x, others = {} }
end
return { new = Queue.new, plain = plain, keep = keep }
