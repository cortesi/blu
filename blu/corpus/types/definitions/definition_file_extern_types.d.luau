
        declare extern type Foo with
            X: number

            function inheritance(self): number
        end

        declare extern type Bar extends Foo with
            Y: number

            function foo(self, x: number): number
            function foo(self, x: string): string

            function __add(self, other: Bar): Bar
        end
    