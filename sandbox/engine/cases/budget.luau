local n = 0
canvas.animate(function()
    n += 1
    canvas.clear("#fff")
    for i = 1, 100 do
        canvas.circle(i, n, 2)
    end
    print(n)
end)
