local json = require("@lib/json")

export type PublicHandle = {
    describe: (self: PublicHandle) -> string,
}

type NestedItem = {
    code: string,
}

type SerializedReport = {
    title: string,
    items: { NestedItem },
}

type Iterated = {
    alpha: number,
    beta: number,
}

type DynamicMap = {
    first: string,
    second: string,
}

type UnknownBound = {
    secret: number,
}

local function sink(x: unknown): string
    return tostring(x)
end

local function make_handle(): PublicHandle
    return {
        describe = function(_self: PublicHandle): string
            return "ok"
        end,
    }
end

local function run(k: string): (string, number, string, string, PublicHandle)
    local report: SerializedReport = {
        title = "hello",
        items = { { code = "A1" } },
    }
    local encoded = json.serialize(report)

    local iter_tbl: Iterated = { alpha = 1, beta = 2 }
    local sum = 0
    for _, v in pairs(iter_tbl) do
        sum += v
    end

    local dyn: DynamicMap = { first = "a", second = "b" }
    local picked = (dyn :: { [string]: string })[k]

    local unk: UnknownBound = { secret = 42 }
    local dumped = sink(unk)

    return encoded, sum, picked, dumped, make_handle()
end

return { run = run }
