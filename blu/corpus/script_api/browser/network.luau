local dom = require("browser/dom")
-- Capture options.
export type Options = { node: dom.Node }
export type Module = { capture: (options: Options) -> {string} }
return {} :: Module
