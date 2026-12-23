
        type A = { B<any> }

        type B<T> = { method: (B<T>) -> () }
    