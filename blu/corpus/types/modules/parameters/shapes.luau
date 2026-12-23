export type Pair<A, B = A> = { first: A, second: B }
export type Call<R, A...> = (A...) -> R
export type Tree<T> = { value: T, kids: { Tree<T> } }
type Hidden<T> = { hidden: T }
export type Shown<T> = { inner: Hidden<T> }
local function leaf<T>(value: T): Tree<T>
    return { value = value, kids = {} }
end
return { leaf = leaf }
