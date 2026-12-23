type Data = { count: number, unused: number }
type Counter = { __index: Counter, up: (Counter) -> number, down: (Counter) -> number, name: string }
type Object = setmetatable<Data, Counter>
local Counter = {} :: Counter
Counter.__index = Counter
Counter.name = "counter"
function Counter.up(self: any): number self.count += 1 return self.count end
Counter.down = function(self: any): number return 0 end
local function run(): number
    local data: Data = { count = 0, unused = 1 }
    local object = setmetatable(data, Counter)
    return (object :: any):up()
end
return { run = run }
