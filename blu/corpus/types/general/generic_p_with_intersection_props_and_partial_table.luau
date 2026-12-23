
        type BaseProps = { tag: string? }
        type ExtraProps = { b1: number? }

        local function Image(props: BaseProps & ExtraProps)
            return nil
        end

        local function createElement<P>(component: (P) -> any, props: P?): any
            return nil
        end

        local _x = createElement(Image, { tag = "test" })
    