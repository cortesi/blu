
                --!strict
                type F<T> = (set: G<T>) -> ()

                export type G<T> = {
                    forEach: (a: F<T>) -> (),
                }

                function X<T>(a: F<T>): ()
                end

                return X
                