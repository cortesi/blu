
type F<K = string, V = (K) -> ()> = (K) -> V
type R = { m: F<R> }
    