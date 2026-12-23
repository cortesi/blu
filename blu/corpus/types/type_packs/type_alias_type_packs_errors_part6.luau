
type Packed<T..., U...> = (T...) -> (U...)
type Other = Packed<number, string>
    