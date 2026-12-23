--!strict
-- What each function needs of its parameters is twice that of the one before.
local function f0(a, b) return a + b end
local function f1(a, b) return f0(a.x, b.y) + f0(a.y, b.x) end
local function f2(a, b) return f1(a.x, b.y) + f1(a.y, b.x) end
local function f3(a, b) return f2(a.x, b.y) + f2(a.y, b.x) end
local function f4(a, b) return f3(a.x, b.y) + f3(a.y, b.x) end
local function f5(a, b) return f4(a.x, b.y) + f4(a.y, b.x) end
local function f6(a, b) return f5(a.x, b.y) + f5(a.y, b.x) end
local function f7(a, b) return f6(a.x, b.y) + f6(a.y, b.x) end
local function f8(a, b) return f7(a.x, b.y) + f7(a.y, b.x) end
local function f9(a, b) return f8(a.x, b.y) + f8(a.y, b.x) end
local function f10(a, b) return f9(a.x, b.y) + f9(a.y, b.x) end
local function f11(a, b) return f10(a.x, b.y) + f10(a.y, b.x) end
local function f12(a, b) return f11(a.x, b.y) + f11(a.y, b.x) end
local function f13(a, b) return f12(a.x, b.y) + f12(a.y, b.x) end
local function f14(a, b) return f13(a.x, b.y) + f13(a.y, b.x) end
local function f15(a, b) return f14(a.x, b.y) + f14(a.y, b.x) end
local function f16(a, b) return f15(a.x, b.y) + f15(a.y, b.x) end
local function f17(a, b) return f16(a.x, b.y) + f16(a.y, b.x) end
local function f18(a, b) return f17(a.x, b.y) + f17(a.y, b.x) end
local function f19(a, b) return f18(a.x, b.y) + f18(a.y, b.x) end
local function f20(a, b) return f19(a.x, b.y) + f19(a.y, b.x) end
local function f21(a, b) return f20(a.x, b.y) + f20(a.y, b.x) end
local function f22(a, b) return f21(a.x, b.y) + f21(a.y, b.x) end
local function f23(a, b) return f22(a.x, b.y) + f22(a.y, b.x) end
local function f24(a, b) return f23(a.x, b.y) + f23(a.y, b.x) end
local function f25(a, b) return f24(a.x, b.y) + f24(a.y, b.x) end
local function f26(a, b) return f25(a.x, b.y) + f25(a.y, b.x) end
local function f27(a, b) return f26(a.x, b.y) + f26(a.y, b.x) end
local function f28(a, b) return f27(a.x, b.y) + f27(a.y, b.x) end
local function f29(a, b) return f28(a.x, b.y) + f28(a.y, b.x) end

