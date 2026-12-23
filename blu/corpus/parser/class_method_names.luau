class A
  function new() end
  function __init() end
  function __index(self) end
  function __foo(self) end
  function __add(self, o) end
end
class B
  function __init(this) end
  function f(self: B) end
end
