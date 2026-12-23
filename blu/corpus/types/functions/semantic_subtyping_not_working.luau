
        --!strict
        local function s(x: string | boolean | nil) end
        local function f(a) return a end
        local function g(a) s(f(a)) end
    