local dom = require("browser/dom")

-- Request options.
export type Options<T> = {
    -- Target node.
    node: dom.Node,
    callback: (value: T) -> Result,
}

-- Result data.
type Result = { ok: boolean }

-- Browser root.
declare browser: {
    -- Runs work.
    run: (options: Options<string>) -> Result,
}
return browser
