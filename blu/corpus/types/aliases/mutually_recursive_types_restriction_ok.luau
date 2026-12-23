
        type Tree<T> = { data: T, children: Forest<T> }
        type Forest<T> = {Tree<T>}
    