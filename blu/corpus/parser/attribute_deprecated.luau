@[deprecated "x"] function a() end
@[deprecated {use = "b", reason = "c"}] function b() end
@[deprecated {other = "b"}] function c() end
@[deprecated {use = 1}] function d() end
@[deprecated {use = f()}] function e() end
@[deprecated {"b"}] function f() end
@[deprecated({use = "x"})] function g() end
@[deprecated(1)] function h() end
@[deprecated({}, 1)] function i() end
@[deprecated()] function j() end
@[native {1, [2] = 3}] function k() end
