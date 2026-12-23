type T = string
type U = number
type Default = boolean
export type Options<T = Default> = { value: T }
export type Module = { run: <U>(value: U, options: Options) -> U }
return {} :: Module
