--- Read and write JSON documents. Array indexes in paths start at 1.
declare json: {
    --- JSON null, distinct from a missing field.
    null: any,
    deserialize: (src: string) -> any,
    serialize: (value: any, pretty_print: boolean?) -> string,
    escape_string: (text: string) -> string,
    object: <T>(props: T) -> T,
    array: <T>(items: {T}?) -> {T},
    ordered: (entries: { { any } }) -> any,
    as_object: (value: any) -> { [string]: any }?,
    as_array: (value: any) -> { any }?,
    get: (value: any, path: { string | number }) -> any,
    get_string: (value: any, path: { string | number }) -> string?,
    get_number: (value: any, path: { string | number }) -> number?,
    get_boolean: (value: any, path: { string | number }) -> boolean?,
    get_array: (value: any, path: { string | number }) -> { any }?,
    get_object: (value: any, path: { string | number }) -> { [string]: any }?,
}
