
                --!strict
                local A = require("Module/A")

                export type TestFileEvent = A.TestFileEvent
                local function accept(event: A.TestFileEvent)
                    return event
                end
                