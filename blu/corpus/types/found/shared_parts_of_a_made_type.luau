--!strict
-- Written out, this type has 2^200 parts, though the function makes only 200.
type function doubled(t)
    for _ = 1, 200 do t = types.intersectionof(t, t) end
    return t
end
local function f(n: doubled<number>): string return n end
