--!strict
export type Shared = number
type PrivateShared = Shared
type FnHandler<R> = <T>(value: T) -> R
type TypeofHandler<R> = typeof(function<T>(value: T): R
return nil :: any
end)
type PackHandler<R...> = <T...>(T...) -> (R...)
export type MakeFn<T> = FnHandler<T>
export type MakeTypeof<T> = TypeofHandler<T>
export type MakePack<T...> = PackHandler<T...>
export type ShadowedShared<U> = <Shared>(x: Shared, u: U) -> PrivateShared
export type AppliedShared<U> = FnHandler<Shared>
return {}
