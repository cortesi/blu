
        type Node = string | number | { [string]: Node }
        type BaseProps = { tag: string?, children: Node? }
        type ExtraProps = { size: number? }
        local function View(props: BaseProps & ExtraProps)
            return nil
        end
        local function createElement<P>(component: (P) -> any, props: P?): any
            return nil
        end
        local _x = createElement(View, { tag = "hello" })
    