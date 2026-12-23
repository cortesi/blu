
type Packed<T..., U...> = (T...) -> (U...)
type Other<S...> = Packed<S..., string>
    