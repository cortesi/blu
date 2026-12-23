
        local function createElement<P>(component: (P) -> any, props: P?): any
            return nil
        end

        local function MyComponent(props: { x: number, y: number? })
            return nil
        end

        createElement(MyComponent, { x = 1 })
    