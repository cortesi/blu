type Up<T> = { next: Down<{ T }> }
type Down<T> = { next: Up<{ T }> }
type Turn<A, B, C> = { first: A, turned: Turned<B, C, A> }
type Turned<A, B, C> = { first: A, turned: Turn<A, B, C> }
type Holds<T> = { value: T, list: List<{ T }> }
type List<T> = { items: { T } }
local turn: Turn<number, string, boolean> = nil :: any
local first: string = turn.turned.first
local wrong: string = turn.first
local holds: Holds<number> = nil :: any
local number: number = holds.list.items[1][1]
return nil
