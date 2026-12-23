-- Each call of itself can leave an argument out, or pass another type.
local function dump(t, indent)
    indent = indent or 0
    for k, v in pairs(t) do
        if type(v) == "table" then
            dump(v, indent + 1)
            dump(v)
        end
    end
end
dump({})

local function visit(node, depth)
    if node then
        visit(node.left, 1)
        visit(node.right)
        visit(node.right, "deep")
    end
end

local function first(a: number?): number
    repeat
        return 10
    until a ~= nil
end
first(4)
