
        function f(a:any) return a end
        function g() return end
        function h() end

        g(h())
        f(g(),h())
    