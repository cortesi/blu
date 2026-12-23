declare class A
  [number]: string
  [string]: number
  read x: number
  write y: string
  other z: boolean
  function f(self, a: number, ...: string): (number, string)
  function g(a: number)
  function h(self, a)
  function i(self, ...)
  function j<T, U...>(self, ...U...): T
  5
end
