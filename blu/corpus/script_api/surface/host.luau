-- An order.
type Order = { id: number, lines: { Line }, note: string? }
type Line = { sku: string, count: number }
type Tree = { name: string, children: { Tree } }
--[[ Doors that
     the host owns. ]]
declare extern type Door with
    -- Knocks.
    read knock: (self: Door, number?) -> string
    read number: number
    function fits(self, key: Key): boolean
end
declare class Base
    id: number
end
declare class Key extends Base
    [string]: any
end
declare doors: { read open: () -> Door, read key: (code: number) -> Key }
declare shop: { read save: (order: Order) -> Tree, read ["odd name"]: () -> () }
-- Finds one.
declare find: (number) -> Order?
declare function overloaded(value: string): number
-- Or a number.
declare function overloaded(value: number): number
declare Big: { a: { b: { c: Line } } }
