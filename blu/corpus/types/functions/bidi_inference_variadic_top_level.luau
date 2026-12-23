
        local Context = {}
        Context.__index = Context
        type ContextData = {}
        type Context = setmetatable<ContextData, typeof(Context)>
        function Context.text(self: Context, text: string): string
            return text
        end
        type Handler = (Context) -> string
        local function post(path: string, first: Handler, ...: Handler)
        end
        post(
            "/validate",
            function(c)
                return c:text("ok")
            end,
            function(c)
                return c:text(`not ok`)
            end
        )
    