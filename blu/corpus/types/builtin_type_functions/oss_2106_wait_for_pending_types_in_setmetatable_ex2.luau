
        local MyClass = {}
        local MyClassMetatable = { __index = MyClass }
        table.freeze(MyClassMetatable)

        type CommonFields<T> = { read name: T }
        type MyClass = setmetatable<CommonFields<string>, typeof(MyClassMetatable)>

        function MyClass.new(name: string): MyClass
            return setmetatable({ name = name }, MyClassMetatable)
        end

        function MyClass.hello(self: MyClass): string
            return `Hello, {self.name}!`
        end

        local instance = MyClass.new("World")
        local g = instance:hello()
    