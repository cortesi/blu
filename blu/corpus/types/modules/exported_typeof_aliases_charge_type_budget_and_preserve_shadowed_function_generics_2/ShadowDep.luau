--!strict
type Priv = number
export type Pub = boolean
type Inner<T> = typeof(function<T, Priv, Pub>(x: T, y: Priv, z: Pub): (T, Priv, Pub)
return x, y, z
end)
type ForwardBad<T = typeof(nil :: U), U = number> = T
type ForwardShadowed<T = <U>(U) -> U, U = number> = T
export type ShadowFn<T> = Inner<T>
export type ShadowedDefault = ForwardShadowed
export type BadDefault = ForwardBad
return {}
