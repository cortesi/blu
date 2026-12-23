declare class Parent
    method: (Parent) -> ()
    virtual_method: (Parent) -> ()
end

declare class Child extends Parent
end

declare class AnotherChild extends Parent
end

declare class Unrelated
end

declare Parent: Parent
declare Child: Child
declare AnotherChild: AnotherChild
declare Unrelated: Unrelated
