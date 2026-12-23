export type Options<T = Default, U = T, P... = (U, Extra)> = { value: U, callback: (P...) -> Result }
