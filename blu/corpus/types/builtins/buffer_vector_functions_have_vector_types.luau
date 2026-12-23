
        local b = buffer.create(24)
        local v2 = buffer.readvectorf32x2(b, 0)
        local v3 = buffer.readvectorf32x3(b, 0)
        buffer.writevectorf32x2(b, 0, vector.create(1, 2))
        buffer.writevectorf32x3(b, 0, vector.create(1, 2, 3))
    