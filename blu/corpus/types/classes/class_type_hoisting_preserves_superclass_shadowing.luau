
local open class Foo
    public a: number
end

do
    local class Foo extends Foo
        public b: number
    end

    local function getA(foo: Foo): number
        return foo.a
    end
end
    