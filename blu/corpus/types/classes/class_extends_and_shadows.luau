
local open class Foo 
    public a: number 
end
do 
    local class Foo extends Foo 
        public b: number 
    end
    local x = Foo{b=1}
    local s: string = x.zzz 
end
    