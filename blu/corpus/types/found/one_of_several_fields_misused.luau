--!strict
type Point = { x: number, y: number, name: string, tag: string?, read fixed: number }
local function a(p: Point, key: "x" | "name"): number return p[key] end
local function b(p: Point, key: "x" | "z") return p[key] end
local function c(p: Point, key: "x" | "name") p[key] = 1 end
local function d(p: Point, key: "x" | "fixed") p[key] = 1 end
local function e(p: Point, key: "tag" | "name"): string
    if p.tag then
        p[key] = "new"
        return p.tag
    end
    return ""
end
type Tag = { tag: string?, other: string? }
local function f(p: Tag, key: "tag" | "other"): string
    if p.tag then
        p[key] = nil
        return p.tag
    end
    return ""
end
local function g(p: Point?, key: "x" | "y"): number return p[key] end
local function h(p: Point, key: string) return p[key] end
type Kind = { kind: "a" | "b", other: "a" | "b" }
type Shape = { kind: "a", other: "a" | "b", x: number } | { kind: "b", other: "a" | "b", y: string }
local function i(s: Shape, key: "kind" | "other")
    if s.kind == "a" then
        s[key] = "b"
        return s.x
    end
    return 0
end
local function j(p: Point, key: "z" | "w") return p[key] end
return { a, b, c, d, e, f, g, h, i, j }
