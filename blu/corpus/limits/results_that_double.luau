--!strict
-- The result of each function holds two of the one before.
local function f0(a) return {a} end
local function f1(a) return { l = f0(a), r = f0(a) } end
local function f2(a) return { l = f1(a), r = f1(a) } end
local function f3(a) return { l = f2(a), r = f2(a) } end
local function f4(a) return { l = f3(a), r = f3(a) } end
local function f5(a) return { l = f4(a), r = f4(a) } end
local function f6(a) return { l = f5(a), r = f5(a) } end
local function f7(a) return { l = f6(a), r = f6(a) } end
local function f8(a) return { l = f7(a), r = f7(a) } end
local function f9(a) return { l = f8(a), r = f8(a) } end
local function f10(a) return { l = f9(a), r = f9(a) } end
local function f11(a) return { l = f10(a), r = f10(a) } end
local function f12(a) return { l = f11(a), r = f11(a) } end
local function f13(a) return { l = f12(a), r = f12(a) } end
local function f14(a) return { l = f13(a), r = f13(a) } end
local function f15(a) return { l = f14(a), r = f14(a) } end
local function f16(a) return { l = f15(a), r = f15(a) } end
local function f17(a) return { l = f16(a), r = f16(a) } end
local function f18(a) return { l = f17(a), r = f17(a) } end
local function f19(a) return { l = f18(a), r = f18(a) } end
local function f20(a) return { l = f19(a), r = f19(a) } end
local function f21(a) return { l = f20(a), r = f20(a) } end
local function f22(a) return { l = f21(a), r = f21(a) } end
local function f23(a) return { l = f22(a), r = f22(a) } end
local function f24(a) return { l = f23(a), r = f23(a) } end
local function f25(a) return { l = f24(a), r = f24(a) } end
local function f26(a) return { l = f25(a), r = f25(a) } end
local function f27(a) return { l = f26(a), r = f26(a) } end
local function f28(a) return { l = f27(a), r = f27(a) } end
local function f29(a) return { l = f28(a), r = f28(a) } end
local x: string = f29(1)
