
type Packed<T, U> = (T, U) -> ()
type B<X...> = Packed<number, string, X...>
    