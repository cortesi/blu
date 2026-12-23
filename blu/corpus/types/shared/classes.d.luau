declare class Connection
    Connect: (Connection, (BaseClass) -> ()) -> ()
end

declare class BaseClass
    BaseField: number
    Touched: Connection
    BaseMethod: (BaseClass, number) -> ()
end

declare class ChildClass extends BaseClass
    Method: (ChildClass) -> string
end

declare class GrandChild extends ChildClass
    Method: (GrandChild) -> string
end

declare class AnotherChild extends BaseClass
    Method: (AnotherChild) -> string
end

declare class UnrelatedClass
end

declare class Vector2
    X: number
    Y: number
    __add: (Vector2, Vector2) -> Vector2
    __mul: ((Vector2, Vector2) -> Vector2) & ((Vector2, number) -> Vector2)
end

declare class CallableClass
    __call: (CallableClass, string) -> number
end

declare class IndexableClass
    [number | string]: number
end

declare class IndexableNumericKeyClass
    [number]: number
end

declare class ClassWithGenericMethod
    read identity: <T>(T) -> T
end

declare BaseClass: { StaticMethod: () -> number, Clone: (BaseClass) -> BaseClass, New: () -> BaseClass }
declare ChildClass: { StaticMethod: () -> number, Clone: (BaseClass) -> BaseClass, New: () -> ChildClass }
declare GrandChild: { StaticMethod: () -> number, Clone: (BaseClass) -> BaseClass, New: () -> GrandChild }
declare AnotherChild: { StaticMethod: () -> number, Clone: (BaseClass) -> BaseClass, New: () -> AnotherChild }
declare UnrelatedClass: { New: () -> UnrelatedClass }
declare Vector2: { New: (number, number) -> Vector2 }
declare ClassWithGenericMethod: ClassWithGenericMethod
declare confusingBaseClassInstance: BaseClass
