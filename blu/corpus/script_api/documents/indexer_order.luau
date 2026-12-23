declare class Child extends Base
    first: A
    [Key]: Value
    last: Later
    repeated: Key
end
export type Container<T> = {
    nested: { [Key]: Wrapper<T>, field: Later, repeated: Key },
    [Middle]: Value,
    last: Tail,
}
