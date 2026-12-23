type A = number | string & boolean
type B = number & string | boolean
type C = (number | string) & boolean
type D = | number | string?
type E = & number & string
type F = number? & string
type G = (() -> ())?
type H = number??
