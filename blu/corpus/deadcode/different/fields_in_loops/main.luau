type Looped = { a: number, b: number }
type Indexed = { c: number, d: number }
type Chosen = { e: number, f: number, g: number }
type Direct = { h: number, i: number }
type Safe = { j: number, k: number }
type Listed = { l: number }
type Key = "e" | "f"
local function run(name: string, key: Key, at: number)
    local looped: Looped = { a = 1, b = 2 }
    for k, v in looped :: any do print(k, v) end
    local indexed: Indexed = { c = 1, d = 2 }
    print((indexed :: any)[name])
    local chosen: Chosen = { e = 1, f = 2, g = 3 }
    print((chosen :: any)[key])
    local direct: Direct = { h = 1, i = 2 }
    print(next(direct))
    local list: { Listed } = { { l = 1 } }
    for _, item in list do print(item) end
    print(list[at])
    local safe: Safe = { j = 1, k = 2 }
    print(safe.j)
end
return { run = run }
