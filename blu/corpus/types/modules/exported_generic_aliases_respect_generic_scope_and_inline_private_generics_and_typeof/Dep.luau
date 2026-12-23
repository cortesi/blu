--!strict
type T = number
type Pair<A, B = A> = { first: A, second: B, tag: T }
type Call<A, R...> = (A) -> (R...)
type PrivTag = number
export type Public = boolean
export type Box<T, U = T> = {
value: T,
fallback: U,
id: <T>(x: T) -> T,
}
export type Named<T> = Pair<string, T>
export type NumCall<T...> = Call<number, T...>
export type WithTypeof<T> = {
item: T,
mirrored: typeof((nil :: any) :: T),
priv_num: typeof((nil :: any) :: PrivTag),
pub_bool: typeof((nil :: any) :: Public),
}
return {}