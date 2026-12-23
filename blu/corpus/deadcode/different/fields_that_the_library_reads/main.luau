type Words = { hello: string, bye: string }
type Names = { one: string, two: string }
type Kept = { sorted: number, spare: number }
type Seen = { p: number, q: number }
type Fallback = { m: number, n: number }
type Day = { year: number, month: number, day: number }
local function translate(text: string, words: any): string return (string.gsub(text, "%w+", words)) end
local function translate_too(text: string, words: any): string return (text:gsub("%w+", words)) end
local function seconds(day: any): number return os.time(day) end
local function run(text: string, name: string)
    local words: Words = { hello = "hallo", bye = "tschüss" }
    print(translate(text, words))
    local names: Names = { one = "eins", two = "zwei" }
    print(translate_too(text, names))
    local day: Day = { year = 2000, month = 1, day = 2 }
    print(seconds(day))
    local kept: Kept = { sorted = 1, spare = 2 }
    local list = { kept }
    table.sort(list, function(a, b) return a.sorted < b.sorted end)
    local seen: Seen = { p = 1, q = 2 }
    print(pcall(function(x: Seen) return x end, seen))
    local fallback: Fallback = { m = 1, n = 2 }
    local object = setmetatable({}, { __index = fallback })
    print((object :: any)[name])
end
return { run = run }
