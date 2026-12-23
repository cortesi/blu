--!strict
local function maybe<T>(v: T): T? return v end
local node = {next = 1}
repeat
    print(node.next)
    node = maybe(node)
until node
