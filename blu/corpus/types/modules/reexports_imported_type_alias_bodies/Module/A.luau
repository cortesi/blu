
                --!strict
                type KeyOfTestEvents = "test-file-start" | "test-file-success" | "test-file-failure"
                type MyAny = any

                export type TestFileEvent<T = KeyOfTestEvents> = (
                    eventName: T,
                    args: any
                ) -> MyAny

                return {}
                