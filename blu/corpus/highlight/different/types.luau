type Value = string | number
type Both = { x: number } & { read y: string, [string]: boolean }
type Maybe<T, U...> = (T?, U...) -> (name: string, ...T)
export type Tree = { type: "leaf" } | { type: "node", next: Tree }
local x: Value, y: Shapes.Circle = 1, nil
function foo<T>(x: T, ...: number): T return x :: any end
local z: typeof(x) = nil
local n: never
(assert)(z)
