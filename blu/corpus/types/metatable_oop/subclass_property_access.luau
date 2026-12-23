
        type Instance = { Name: string }

        const Base = {}
        Base.__index = {}

        export type Class = setmetatable<{ read instance: Instance }, typeof(Base)>

        function Base.new(instance: Instance): Class
            return setmetatable({ instance = instance, }, Base)
        end

        function Base.ChangeName(self: Class, name: string): ()
            error("Override required.")
        end

        const Derived = setmetatable({}, Base)
        Derived.__index = Derived

        export type Subclass = setmetatable<Class & { --[[ new members here ]] }, typeof(Derived)>

        function Derived.new(instance: Instance): Subclass
            return table.freeze(setmetatable(Base.new(instance), Derived))
        end

        function Derived.ChangeName(self: Subclass, name: string): ()
            self.instance.Name = name -- TypeError: Type 'Class' does not have key 'instance'
        end

        return Derived
    