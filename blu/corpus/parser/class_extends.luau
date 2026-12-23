class A end
local m = {}
class B extends A end
class C extends m.X end
class D extends m["X"] end
class E extends 1 end
