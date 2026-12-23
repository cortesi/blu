type Log = { time: number, name: string }
local function run(): string
    local log: Log = { time = os.clock(), name = "x" }
    return log.name
end
return { run = run }
