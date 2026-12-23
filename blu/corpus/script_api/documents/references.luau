declare class Child extends Base
    first: A
    repeated: Base
    [Key]: Value
end
declare function combine(first: A, second: B, ...: A): (B, C, ...A)
