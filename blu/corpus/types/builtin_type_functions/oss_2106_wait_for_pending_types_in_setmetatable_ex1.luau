
        local MyClass = {}
        local MyClassMetatable = table.freeze({  __index = MyClass })

        type MyClass = setmetatable<{ name: string }, typeof(MyClassMetatable)>

        function MyClass.new(name: string): MyClass
            return setmetatable({ name = name }, MyClassMetatable)
        end

        function MyClass.hello(self: MyClass): string
            return `Hello, {self.name}!`
        end

        local instance = MyClass.new("World")
        local g = instance:hello()
    