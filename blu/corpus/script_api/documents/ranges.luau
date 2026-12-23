-- Class docs.
declare class Widget
    -- Read field docs.
    read name: string
    -- Write field docs.
    write count: number
    -- Method docs.
    function compute(self): (number)?
end

-- Extern class docs.
declare extern type Handle with
    read id: number
end

-- Table docs.
export type Surface = {
    -- Read table field docs.
    read title: string,
    -- Callback docs.
    callback: () -> (string)?,
}

-- Global docs.
declare factory: () -> (Widget)?

-- Checked function docs.
@checked declare function first(value: string): (number)?

-- Bracketed attribute function docs.
@[native] declare function second()

-- Bare function docs.
declare function third(): ()
