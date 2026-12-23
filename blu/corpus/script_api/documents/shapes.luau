export type A = (read { x: { y: B, ["a b"]: C? }, [1]: D }) | { z: E & F }
export type Arr = { read Element }
export type Fn = (<T...>(T...) -> ...G) & ((number) -> (H, I...))
export type Opt = ((x: J) -> K)?
export type Union =
    | { kind: "a", a: L }
    | { kind: "b", b: M<N, (O, P), Q...> }
export type Typed = typeof(setmetatable({}, {}))
declare function many(...: R): ...S
declare function none(a: T)
declare function packs<U...>(...: U...): (U...)
declare class Methods
    function one(self, a: V, ...: W): (X, Y)
    function two(self)
    write [string]: Z
end
declare g: { read [string]: any, f: () -> () };
type semi = number;
declare h: number
return {} :: Module
