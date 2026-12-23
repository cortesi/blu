
        declare extern
type Foo
            prop:
number
            function method(self, : number): string
        end

        declare extern type +  Bar return [extends Foo
            prop2: string
        end
    