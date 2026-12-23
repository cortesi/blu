local dom = require("dom")
export type Options<T> = {
    nested: { value: T, wrapped: Wrapper<T> },
    callback: <U>(T, U, dom.T) -> (U, T),
    outside: U,
}
declare function identity<T>(value: T, wrapped: Wrapper<T>): T
declare class Factory
    create: <T>(T) -> Wrapper<T>
    outside: T
end
