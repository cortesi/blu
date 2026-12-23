
        export type X<T, U> = { a: T, b: U, C: X<T, U>? }
        return {}
    