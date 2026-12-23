type A<T = number, U> = T
type B<T... = ...number, U...> = (T...) -> U...
type C<T..., U> = T
type D<T... = > = T
type E<T... = number> = T
type F<T... = () -> ()> = T
type G<T... = (number, string)> = T
type H<T,> = T
type I<1> = T
