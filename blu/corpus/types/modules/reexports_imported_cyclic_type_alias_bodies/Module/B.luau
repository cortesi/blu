
                --!strict
                local A = require("Module/A")

                export type G<T> = A.G<T>

                return {
                    A = A,
                }
                