--!strict
type id<T> = T
type second<A, B> = id<B>
type A = id<A>
type B = id<id<B>>
type C = second<number, C>
-- Of these, nothing is wrong.
type D = second<D, number>
type Box<T> = { value: T }
type Optional<T> = T?
type Tree = Box<Optional<Tree>>
local d: D = 1
local tree: Tree = { value = { value = nil } }
return { d = d, tree = tree }
