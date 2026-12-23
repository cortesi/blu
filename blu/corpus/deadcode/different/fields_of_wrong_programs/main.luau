type Same = { a: number, b: number }
local function run(): string
    local same: Same = { a = 1, b = 2 }
    return same.a
end
return { run = run }
