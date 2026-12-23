-- Functions that each capture the two before.
local a0 = f()
while f() do
local function f0() return a0 end
local function f1() return f0 end
local function f2() return f1, f0 end
local function f3() return f2, f1 end
local function f4() return f3, f2 end
local function f5() return f4, f3 end
local function f6() return f5, f4 end
local function f7() return f6, f5 end
local function f8() return f7, f6 end
local function f9() return f8, f7 end
local function f10() return f9, f8 end
local function f11() return f10, f9 end
local function f12() return f11, f10 end
local function f13() return f12, f11 end
local function f14() return f13, f12 end
local function f15() return f14, f13 end
local function f16() return f15, f14 end
local function f17() return f16, f15 end
local function f18() return f17, f16 end
local function f19() return f18, f17 end
local function f20() return f19, f18 end
local function f21() return f20, f19 end
local function f22() return f21, f20 end
local function f23() return f22, f21 end
local function f24() return f23, f22 end
local function f25() return f24, f23 end
local function f26() return f25, f24 end
local function f27() return f26, f25 end
local function f28() return f27, f26 end
local function f29() return f28, f27 end
local function f30() return f29, f28 end
local function f31() return f30, f29 end
local function f32() return f31, f30 end
local function f33() return f32, f31 end
local function f34() return f33, f32 end
local function f35() return f34, f33 end
local function f36() return f35, f34 end
local function f37() return f36, f35 end
local function f38() return f37, f36 end
local function f39() return f38, f37 end
local function f40() return f39, f38 end
local function f41() return f40, f39 end
local function f42() return f41, f40 end
local function f43() return f42, f41 end
local function f44() return f43, f42 end
local function f45() return f44, f43 end
local function f46() return f45, f44 end
local function f47() return f46, f45 end
local function f48() return f47, f46 end
local function f49() return f48, f47 end
local function f50() return f49, f48 end
local function f51() return f50, f49 end
local function f52() return f51, f50 end
local function f53() return f52, f51 end
local function f54() return f53, f52 end
local function f55() return f54, f53 end
local function f56() return f55, f54 end
local function f57() return f56, f55 end
local function f58() return f57, f56 end
local function f59() return f58, f57 end
end
