--!strict
type Point = { x: number, y: number, name: string, tag: string? }
local function pick(p: Point, key: "x" | "y"): number return p[key] end
local function put(p: Point, key: "x" | "y", v: number) p[key] = v p[key] += 1 end
local function mixed(p: Point, key: "x" | "name"): number | string return p[key] end
local function opt(p: Point, key: "name" | "tag"): string return p[key] or "none" end
local function maybe(p: Point?, key: "x" | "y"): number return if p then p[key] else 0 end
type Shape = { kind: "a", x: number, y: number } | { kind: "b", x: number, y: number }
local function either(s: Shape, key: "x" | "y"): number return s[key] end
local t = { a = 1, b = 2 }
local key: "a" | "b" = if #tostring(t) > 3 then "a" else "b"
local n: number = t[key]
t[key] = 5
local words: { [string]: number } = {}
words[key] = n
local w: number = words[key]
local class = setmetatable({ q = 1, r = 2 }, { __index = { s = 3 } })
local z: number = class[if n > 1 then "q" :: "q" | "s" else "s" :: "q" | "s"]
print(w, z)
return { pick, put, mixed, opt, maybe, either }
