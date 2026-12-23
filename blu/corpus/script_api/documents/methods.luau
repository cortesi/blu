export type Container = {
    callback: ((((value: string) -> number))),
    label: ((((string)))),
}
declare class Widget
    callback: ((((value: string) -> number)))
    label: ((((string))))
    function explicit(self, value: string): number
end
