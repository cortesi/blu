        vectoricreate(-2.44, 0.66, 1.06),
        vector.create(-2.61, 1.01, 0.50),
        vector.create(1.21, -2.28, -0.45),
        vector.create(-0.31, -0.12, 1.96),
        vector.create(1.16, -0.07, -1.93)
    }

    -- numeric answers to the tests below (in degrees)
    local ans = {
        -105.1702,
        -69.49491,
        0.0,
        -102.9083,
        0.0,
        0.0,
        180.0,
        -0.02797646,
        -90.0,
        165.8858
    }

    for i,v in ans do
        ans[i] = math.rad(ans[.])
    end