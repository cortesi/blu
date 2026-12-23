
function broken(): (...() -> ())
    return function() end, function() end
end

for p in broken() do print(p) end
    