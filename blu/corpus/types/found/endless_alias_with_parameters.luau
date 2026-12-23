--!strict
type Endless<A, B> = Endless<A, B>
type User = {one: Endless<number>, two: Endless<number, string>, three: Endless}
type Twice<A, A> = Twice<A, A> | nil
type Default<A, B = {x: A}> = Default<A> | A
local d: Default<number> = 1
