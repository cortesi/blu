@checked declare function abs(n: number): number
@checked declare function lower(s: string): string
declare function cond(): boolean
@checked declare function contrived(n: Not<number>): number

@checked declare function onlyNums(...: number): number
@checked declare function mixedArgs(x: string, ...: number): number
@checked declare function optionalArg(x: string?): number
declare foo: {
    bar: @checked (number) -> number,
}

@checked declare function optionalArgsAtTheEnd1(x: string, y: number?, z: number?): number
@checked declare function optionalArgsAtTheEnd2(x: string, y: number?, z: string): number

type DateTypeArg = {
    year: number,
    month: number,
    day: number,
    hour: number?,
    min: number?,
    sec: number?,
    isdst: boolean?,
}

declare os: {
    time: @checked (time: DateTypeArg?) -> number,
}

@checked declare function require(target: any): any
@checked declare function getAllTheArgsWrong(one: string, two: number, three: boolean): any
