-- While `T` is being read, what `Box<U>` stands for has to wait. Choosing an overload tries it, and forgets it again.
type Box<U> = { value: U }
type T = {
    a: typeof(((nil :: any) :: (<U>(U, Box<U>) -> Box<U>) & ((string) -> string))(1, (nil :: any) :: Box<number>)),
    b: Box<string>,
}
local t: T = nil :: any
local x: number = t.a.value
local y: string = t.b.value
local z: Box<number> = { value = 1 }
