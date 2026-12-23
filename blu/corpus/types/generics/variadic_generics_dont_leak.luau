
        local function makeApplier<A..., R...>(f: (A...) -> (R...))
            return function (... : A...): R...
                f(...)
            end
        end
        local function add(x: number, y: number): number return x + y end
        local f = makeApplier(add)
    