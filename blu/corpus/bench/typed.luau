--!strict
-- Synthetic frontend benchmark corpus (generated, deterministic).
do
    type AlphaItem0 = { id: number, name: string, weight: number, tags: { string }? }
    local alpha_registry0: { [number]: AlphaItem0 } = {}
    local delta_names0 = { "alpha", "delta", "foxtrot", "alpha_delta", "foxtrot_0" }

    local function make_alpha0(id: number, weight: number): AlphaItem0
        return {
            id = id,
            name = delta_names0[(id % #delta_names0) + 1],
            weight = weight * 0.0 + 1,
            tags = nil,
        }
    end

    local function score_delta0(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 1
        else
            s = s + (item.weight - 0.0) / 10
        end
        return s
    end

    local function describe_foxtrot0(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 1 do
        local item = make_alpha0(id, id * 0.25)
        alpha_registry0[id] = item
        if score_delta0(item) > 10 then
            alpha_registry0[id] = nil
        end
    end

    local total0 = 0
    local labels0: { string } = {}
    for id, item in pairs(alpha_registry0) do
        total0 += score_delta0(item)
        if id % 7 == 0 then
            labels0[#labels0 + 1] = describe_foxtrot0(item)
        end
    end

    while total0 > 100 do
        total0 = total0 / 2 - 1
    end

    local function fold_alpha0(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "delta_" .. tostring(v % 16)
            acc = acc + (#key + v) % 10
        end
        return acc
    end

    total0 = fold_alpha0(total0, 1, 1)
    _G["result_alpha_0"] = { total = total0, labels = labels0 }
end
do
    type BravoItem1 = { id: number, name: string, weight: number, tags: { string }? }
    local bravo_registry1: { [number]: BravoItem1 } = {}
    local kilo_names1 = { "bravo", "kilo", "sierra", "bravo_kilo", "sierra_1" }

    local function make_bravo1(id: number, weight: number): BravoItem1
        return {
            id = id,
            name = kilo_names1[(id % #kilo_names1) + 1],
            weight = weight * 12.125 + 38,
            tags = nil,
        }
    end

    local function score_kilo1(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 38
        else
            s = s + (item.weight - 12.125) / 63
        end
        return s
    end

    local function describe_sierra1(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 38 do
        local item = make_bravo1(id, id * 0.25)
        bravo_registry1[id] = item
        if score_kilo1(item) > 63 then
            bravo_registry1[id] = nil
        end
    end

    local total1 = 0
    local labels1: { string } = {}
    for id, item in pairs(bravo_registry1) do
        total1 += score_kilo1(item)
        if id % 7 == 0 then
            labels1[#labels1 + 1] = describe_sierra1(item)
        end
    end

    while total1 > 630 do
        total1 = total1 / 2 - 38
    end

    local function fold_bravo1(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "kilo_" .. tostring(v % 16)
            acc = acc + (#key + v) % 63
        end
        return acc
    end

    total1 = fold_bravo1(total1, 1, 38)
    _G["result_bravo_1"] = { total = total1, labels = labels1 }
end
do
    type CharlieItem2 = { id: number, name: string, weight: number, tags: { string }? }
    local charlie_registry2: { [number]: CharlieItem2 } = {}
    local romeo_names2 = { "charlie", "romeo", "foxtrot", "charlie_romeo", "foxtrot_2" }

    local function make_charlie2(id: number, weight: number): CharlieItem2
        return {
            id = id,
            name = romeo_names2[(id % #romeo_names2) + 1],
            weight = weight * 24.25 + 75,
            tags = nil,
        }
    end

    local function score_romeo2(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 75
        else
            s = s + (item.weight - 24.25) / 116
        end
        return s
    end

    local function describe_foxtrot2(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 75 do
        local item = make_charlie2(id, id * 0.25)
        charlie_registry2[id] = item
        if score_romeo2(item) > 116 then
            charlie_registry2[id] = nil
        end
    end

    local total2 = 0
    local labels2: { string } = {}
    for id, item in pairs(charlie_registry2) do
        total2 += score_romeo2(item)
        if id % 7 == 0 then
            labels2[#labels2 + 1] = describe_foxtrot2(item)
        end
    end

    while total2 > 1160 do
        total2 = total2 / 2 - 75
    end

    local function fold_charlie2(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "romeo_" .. tostring(v % 16)
            acc = acc + (#key + v) % 116
        end
        return acc
    end

    total2 = fold_charlie2(total2, 1, 75)
    _G["result_charlie_2"] = { total = total2, labels = labels2 }
end
do
    type DeltaItem3 = { id: number, name: string, weight: number, tags: { string }? }
    local delta_registry3: { [number]: DeltaItem3 } = {}
    local yankee_names3 = { "delta", "yankee", "sierra", "delta_yankee", "sierra_3" }

    local function make_delta3(id: number, weight: number): DeltaItem3
        return {
            id = id,
            name = yankee_names3[(id % #yankee_names3) + 1],
            weight = weight * 36.375 + 12,
            tags = nil,
        }
    end

    local function score_yankee3(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 12
        else
            s = s + (item.weight - 36.375) / 169
        end
        return s
    end

    local function describe_sierra3(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 12 do
        local item = make_delta3(id, id * 0.25)
        delta_registry3[id] = item
        if score_yankee3(item) > 169 then
            delta_registry3[id] = nil
        end
    end

    local total3 = 0
    local labels3: { string } = {}
    for id, item in pairs(delta_registry3) do
        total3 += score_yankee3(item)
        if id % 7 == 0 then
            labels3[#labels3 + 1] = describe_sierra3(item)
        end
    end

    while total3 > 1690 do
        total3 = total3 / 2 - 12
    end

    local function fold_delta3(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "yankee_" .. tostring(v % 16)
            acc = acc + (#key + v) % 169
        end
        return acc
    end

    total3 = fold_delta3(total3, 1, 12)
    _G["result_delta_3"] = { total = total3, labels = labels3 }
end
do
    type EchoItem4 = { id: number, name: string, weight: number, tags: { string }? }
    local echo_registry4: { [number]: EchoItem4 } = {}
    local foxtrot_names4 = { "echo", "foxtrot", "foxtrot", "echo_foxtrot", "foxtrot_4" }

    local function make_echo4(id: number, weight: number): EchoItem4
        return {
            id = id,
            name = foxtrot_names4[(id % #foxtrot_names4) + 1],
            weight = weight * 48.5 + 49,
            tags = nil,
        }
    end

    local function score_foxtrot4(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 49
        else
            s = s + (item.weight - 48.5) / 222
        end
        return s
    end

    local function describe_foxtrot4(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 49 do
        local item = make_echo4(id, id * 0.25)
        echo_registry4[id] = item
        if score_foxtrot4(item) > 222 then
            echo_registry4[id] = nil
        end
    end

    local total4 = 0
    local labels4: { string } = {}
    for id, item in pairs(echo_registry4) do
        total4 += score_foxtrot4(item)
        if id % 7 == 0 then
            labels4[#labels4 + 1] = describe_foxtrot4(item)
        end
    end

    while total4 > 2220 do
        total4 = total4 / 2 - 49
    end

    local function fold_echo4(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "foxtrot_" .. tostring(v % 16)
            acc = acc + (#key + v) % 222
        end
        return acc
    end

    total4 = fold_echo4(total4, 1, 49)
    _G["result_echo_4"] = { total = total4, labels = labels4 }
end
do
    type FoxtrotItem5 = { id: number, name: string, weight: number, tags: { string }? }
    local foxtrot_registry5: { [number]: FoxtrotItem5 } = {}
    local mike_names5 = { "foxtrot", "mike", "sierra", "foxtrot_mike", "sierra_5" }

    local function make_foxtrot5(id: number, weight: number): FoxtrotItem5
        return {
            id = id,
            name = mike_names5[(id % #mike_names5) + 1],
            weight = weight * 60.625 + 86,
            tags = nil,
        }
    end

    local function score_mike5(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 86
        else
            s = s + (item.weight - 60.625) / 25
        end
        return s
    end

    local function describe_sierra5(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 86 do
        local item = make_foxtrot5(id, id * 0.25)
        foxtrot_registry5[id] = item
        if score_mike5(item) > 25 then
            foxtrot_registry5[id] = nil
        end
    end

    local total5 = 0
    local labels5: { string } = {}
    for id, item in pairs(foxtrot_registry5) do
        total5 += score_mike5(item)
        if id % 7 == 0 then
            labels5[#labels5 + 1] = describe_sierra5(item)
        end
    end

    while total5 > 250 do
        total5 = total5 / 2 - 86
    end

    local function fold_foxtrot5(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "mike_" .. tostring(v % 16)
            acc = acc + (#key + v) % 25
        end
        return acc
    end

    total5 = fold_foxtrot5(total5, 1, 86)
    _G["result_foxtrot_5"] = { total = total5, labels = labels5 }
end
do
    type GolfItem6 = { id: number, name: string, weight: number, tags: { string }? }
    local golf_registry6: { [number]: GolfItem6 } = {}
    local tango_names6 = { "golf", "tango", "foxtrot", "golf_tango", "foxtrot_6" }

    local function make_golf6(id: number, weight: number): GolfItem6
        return {
            id = id,
            name = tango_names6[(id % #tango_names6) + 1],
            weight = weight * 72.75 + 23,
            tags = nil,
        }
    end

    local function score_tango6(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 23
        else
            s = s + (item.weight - 72.75) / 78
        end
        return s
    end

    local function describe_foxtrot6(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 23 do
        local item = make_golf6(id, id * 0.25)
        golf_registry6[id] = item
        if score_tango6(item) > 78 then
            golf_registry6[id] = nil
        end
    end

    local total6 = 0
    local labels6: { string } = {}
    for id, item in pairs(golf_registry6) do
        total6 += score_tango6(item)
        if id % 7 == 0 then
            labels6[#labels6 + 1] = describe_foxtrot6(item)
        end
    end

    while total6 > 780 do
        total6 = total6 / 2 - 23
    end

    local function fold_golf6(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "tango_" .. tostring(v % 16)
            acc = acc + (#key + v) % 78
        end
        return acc
    end

    total6 = fold_golf6(total6, 1, 23)
    _G["result_golf_6"] = { total = total6, labels = labels6 }
end
do
    type HotelItem7 = { id: number, name: string, weight: number, tags: { string }? }
    local hotel_registry7: { [number]: HotelItem7 } = {}
    local alpha_names7 = { "hotel", "alpha", "sierra", "hotel_alpha", "sierra_7" }

    local function make_hotel7(id: number, weight: number): HotelItem7
        return {
            id = id,
            name = alpha_names7[(id % #alpha_names7) + 1],
            weight = weight * 84.875 + 60,
            tags = nil,
        }
    end

    local function score_alpha7(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 60
        else
            s = s + (item.weight - 84.875) / 131
        end
        return s
    end

    local function describe_sierra7(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 60 do
        local item = make_hotel7(id, id * 0.25)
        hotel_registry7[id] = item
        if score_alpha7(item) > 131 then
            hotel_registry7[id] = nil
        end
    end

    local total7 = 0
    local labels7: { string } = {}
    for id, item in pairs(hotel_registry7) do
        total7 += score_alpha7(item)
        if id % 7 == 0 then
            labels7[#labels7 + 1] = describe_sierra7(item)
        end
    end

    while total7 > 1310 do
        total7 = total7 / 2 - 60
    end

    local function fold_hotel7(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "alpha_" .. tostring(v % 16)
            acc = acc + (#key + v) % 131
        end
        return acc
    end

    total7 = fold_hotel7(total7, 1, 60)
    _G["result_hotel_7"] = { total = total7, labels = labels7 }
end
do
    type IndiaItem8 = { id: number, name: string, weight: number, tags: { string }? }
    local india_registry8: { [number]: IndiaItem8 } = {}
    local hotel_names8 = { "india", "hotel", "foxtrot", "india_hotel", "foxtrot_8" }

    local function make_india8(id: number, weight: number): IndiaItem8
        return {
            id = id,
            name = hotel_names8[(id % #hotel_names8) + 1],
            weight = weight * 97.0 + 97,
            tags = nil,
        }
    end

    local function score_hotel8(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 97
        else
            s = s + (item.weight - 97.0) / 184
        end
        return s
    end

    local function describe_foxtrot8(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 97 do
        local item = make_india8(id, id * 0.25)
        india_registry8[id] = item
        if score_hotel8(item) > 184 then
            india_registry8[id] = nil
        end
    end

    local total8 = 0
    local labels8: { string } = {}
    for id, item in pairs(india_registry8) do
        total8 += score_hotel8(item)
        if id % 7 == 0 then
            labels8[#labels8 + 1] = describe_foxtrot8(item)
        end
    end

    while total8 > 1840 do
        total8 = total8 / 2 - 97
    end

    local function fold_india8(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "hotel_" .. tostring(v % 16)
            acc = acc + (#key + v) % 184
        end
        return acc
    end

    total8 = fold_india8(total8, 1, 97)
    _G["result_india_8"] = { total = total8, labels = labels8 }
end
do
    type JulietItem9 = { id: number, name: string, weight: number, tags: { string }? }
    local juliet_registry9: { [number]: JulietItem9 } = {}
    local oscar_names9 = { "juliet", "oscar", "sierra", "juliet_oscar", "sierra_9" }

    local function make_juliet9(id: number, weight: number): JulietItem9
        return {
            id = id,
            name = oscar_names9[(id % #oscar_names9) + 1],
            weight = weight * 109.125 + 34,
            tags = nil,
        }
    end

    local function score_oscar9(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 34
        else
            s = s + (item.weight - 109.125) / 237
        end
        return s
    end

    local function describe_sierra9(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 34 do
        local item = make_juliet9(id, id * 0.25)
        juliet_registry9[id] = item
        if score_oscar9(item) > 237 then
            juliet_registry9[id] = nil
        end
    end

    local total9 = 0
    local labels9: { string } = {}
    for id, item in pairs(juliet_registry9) do
        total9 += score_oscar9(item)
        if id % 7 == 0 then
            labels9[#labels9 + 1] = describe_sierra9(item)
        end
    end

    while total9 > 2370 do
        total9 = total9 / 2 - 34
    end

    local function fold_juliet9(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "oscar_" .. tostring(v % 16)
            acc = acc + (#key + v) % 237
        end
        return acc
    end

    total9 = fold_juliet9(total9, 1, 34)
    _G["result_juliet_9"] = { total = total9, labels = labels9 }
end
do
    type KiloItem10 = { id: number, name: string, weight: number, tags: { string }? }
    local kilo_registry10: { [number]: KiloItem10 } = {}
    local victor_names10 = { "kilo", "victor", "foxtrot", "kilo_victor", "foxtrot_10" }

    local function make_kilo10(id: number, weight: number): KiloItem10
        return {
            id = id,
            name = victor_names10[(id % #victor_names10) + 1],
            weight = weight * 121.25 + 71,
            tags = nil,
        }
    end

    local function score_victor10(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 71
        else
            s = s + (item.weight - 121.25) / 40
        end
        return s
    end

    local function describe_foxtrot10(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 71 do
        local item = make_kilo10(id, id * 0.25)
        kilo_registry10[id] = item
        if score_victor10(item) > 40 then
            kilo_registry10[id] = nil
        end
    end

    local total10 = 0
    local labels10: { string } = {}
    for id, item in pairs(kilo_registry10) do
        total10 += score_victor10(item)
        if id % 7 == 0 then
            labels10[#labels10 + 1] = describe_foxtrot10(item)
        end
    end

    while total10 > 400 do
        total10 = total10 / 2 - 71
    end

    local function fold_kilo10(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "victor_" .. tostring(v % 16)
            acc = acc + (#key + v) % 40
        end
        return acc
    end

    total10 = fold_kilo10(total10, 1, 71)
    _G["result_kilo_10"] = { total = total10, labels = labels10 }
end
do
    type LimaItem11 = { id: number, name: string, weight: number, tags: { string }? }
    local lima_registry11: { [number]: LimaItem11 } = {}
    local charlie_names11 = { "lima", "charlie", "sierra", "lima_charlie", "sierra_11" }

    local function make_lima11(id: number, weight: number): LimaItem11
        return {
            id = id,
            name = charlie_names11[(id % #charlie_names11) + 1],
            weight = weight * 8.375 + 8,
            tags = nil,
        }
    end

    local function score_charlie11(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 8
        else
            s = s + (item.weight - 8.375) / 93
        end
        return s
    end

    local function describe_sierra11(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 8 do
        local item = make_lima11(id, id * 0.25)
        lima_registry11[id] = item
        if score_charlie11(item) > 93 then
            lima_registry11[id] = nil
        end
    end

    local total11 = 0
    local labels11: { string } = {}
    for id, item in pairs(lima_registry11) do
        total11 += score_charlie11(item)
        if id % 7 == 0 then
            labels11[#labels11 + 1] = describe_sierra11(item)
        end
    end

    while total11 > 930 do
        total11 = total11 / 2 - 8
    end

    local function fold_lima11(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "charlie_" .. tostring(v % 16)
            acc = acc + (#key + v) % 93
        end
        return acc
    end

    total11 = fold_lima11(total11, 1, 8)
    _G["result_lima_11"] = { total = total11, labels = labels11 }
end
do
    type MikeItem12 = { id: number, name: string, weight: number, tags: { string }? }
    local mike_registry12: { [number]: MikeItem12 } = {}
    local juliet_names12 = { "mike", "juliet", "foxtrot", "mike_juliet", "foxtrot_12" }

    local function make_mike12(id: number, weight: number): MikeItem12
        return {
            id = id,
            name = juliet_names12[(id % #juliet_names12) + 1],
            weight = weight * 20.5 + 45,
            tags = nil,
        }
    end

    local function score_juliet12(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 45
        else
            s = s + (item.weight - 20.5) / 146
        end
        return s
    end

    local function describe_foxtrot12(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 45 do
        local item = make_mike12(id, id * 0.25)
        mike_registry12[id] = item
        if score_juliet12(item) > 146 then
            mike_registry12[id] = nil
        end
    end

    local total12 = 0
    local labels12: { string } = {}
    for id, item in pairs(mike_registry12) do
        total12 += score_juliet12(item)
        if id % 7 == 0 then
            labels12[#labels12 + 1] = describe_foxtrot12(item)
        end
    end

    while total12 > 1460 do
        total12 = total12 / 2 - 45
    end

    local function fold_mike12(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "juliet_" .. tostring(v % 16)
            acc = acc + (#key + v) % 146
        end
        return acc
    end

    total12 = fold_mike12(total12, 1, 45)
    _G["result_mike_12"] = { total = total12, labels = labels12 }
end
do
    type NovemberItem13 = { id: number, name: string, weight: number, tags: { string }? }
    local november_registry13: { [number]: NovemberItem13 } = {}
    local quebec_names13 = { "november", "quebec", "sierra", "november_quebec", "sierra_13" }

    local function make_november13(id: number, weight: number): NovemberItem13
        return {
            id = id,
            name = quebec_names13[(id % #quebec_names13) + 1],
            weight = weight * 32.625 + 82,
            tags = nil,
        }
    end

    local function score_quebec13(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 82
        else
            s = s + (item.weight - 32.625) / 199
        end
        return s
    end

    local function describe_sierra13(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 82 do
        local item = make_november13(id, id * 0.25)
        november_registry13[id] = item
        if score_quebec13(item) > 199 then
            november_registry13[id] = nil
        end
    end

    local total13 = 0
    local labels13: { string } = {}
    for id, item in pairs(november_registry13) do
        total13 += score_quebec13(item)
        if id % 7 == 0 then
            labels13[#labels13 + 1] = describe_sierra13(item)
        end
    end

    while total13 > 1990 do
        total13 = total13 / 2 - 82
    end

    local function fold_november13(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "quebec_" .. tostring(v % 16)
            acc = acc + (#key + v) % 199
        end
        return acc
    end

    total13 = fold_november13(total13, 1, 82)
    _G["result_november_13"] = { total = total13, labels = labels13 }
end
do
    type OscarItem14 = { id: number, name: string, weight: number, tags: { string }? }
    local oscar_registry14: { [number]: OscarItem14 } = {}
    local xray_names14 = { "oscar", "xray", "foxtrot", "oscar_xray", "foxtrot_14" }

    local function make_oscar14(id: number, weight: number): OscarItem14
        return {
            id = id,
            name = xray_names14[(id % #xray_names14) + 1],
            weight = weight * 44.75 + 19,
            tags = nil,
        }
    end

    local function score_xray14(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 19
        else
            s = s + (item.weight - 44.75) / 252
        end
        return s
    end

    local function describe_foxtrot14(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 19 do
        local item = make_oscar14(id, id * 0.25)
        oscar_registry14[id] = item
        if score_xray14(item) > 252 then
            oscar_registry14[id] = nil
        end
    end

    local total14 = 0
    local labels14: { string } = {}
    for id, item in pairs(oscar_registry14) do
        total14 += score_xray14(item)
        if id % 7 == 0 then
            labels14[#labels14 + 1] = describe_foxtrot14(item)
        end
    end

    while total14 > 2520 do
        total14 = total14 / 2 - 19
    end

    local function fold_oscar14(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "xray_" .. tostring(v % 16)
            acc = acc + (#key + v) % 252
        end
        return acc
    end

    total14 = fold_oscar14(total14, 1, 19)
    _G["result_oscar_14"] = { total = total14, labels = labels14 }
end
do
    type PapaItem15 = { id: number, name: string, weight: number, tags: { string }? }
    local papa_registry15: { [number]: PapaItem15 } = {}
    local echo_names15 = { "papa", "echo", "sierra", "papa_echo", "sierra_15" }

    local function make_papa15(id: number, weight: number): PapaItem15
        return {
            id = id,
            name = echo_names15[(id % #echo_names15) + 1],
            weight = weight * 56.875 + 56,
            tags = nil,
        }
    end

    local function score_echo15(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 56
        else
            s = s + (item.weight - 56.875) / 55
        end
        return s
    end

    local function describe_sierra15(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 56 do
        local item = make_papa15(id, id * 0.25)
        papa_registry15[id] = item
        if score_echo15(item) > 55 then
            papa_registry15[id] = nil
        end
    end

    local total15 = 0
    local labels15: { string } = {}
    for id, item in pairs(papa_registry15) do
        total15 += score_echo15(item)
        if id % 7 == 0 then
            labels15[#labels15 + 1] = describe_sierra15(item)
        end
    end

    while total15 > 550 do
        total15 = total15 / 2 - 56
    end

    local function fold_papa15(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "echo_" .. tostring(v % 16)
            acc = acc + (#key + v) % 55
        end
        return acc
    end

    total15 = fold_papa15(total15, 1, 56)
    _G["result_papa_15"] = { total = total15, labels = labels15 }
end
do
    type QuebecItem16 = { id: number, name: string, weight: number, tags: { string }? }
    local quebec_registry16: { [number]: QuebecItem16 } = {}
    local lima_names16 = { "quebec", "lima", "foxtrot", "quebec_lima", "foxtrot_16" }

    local function make_quebec16(id: number, weight: number): QuebecItem16
        return {
            id = id,
            name = lima_names16[(id % #lima_names16) + 1],
            weight = weight * 69.0 + 93,
            tags = nil,
        }
    end

    local function score_lima16(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 93
        else
            s = s + (item.weight - 69.0) / 108
        end
        return s
    end

    local function describe_foxtrot16(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 93 do
        local item = make_quebec16(id, id * 0.25)
        quebec_registry16[id] = item
        if score_lima16(item) > 108 then
            quebec_registry16[id] = nil
        end
    end

    local total16 = 0
    local labels16: { string } = {}
    for id, item in pairs(quebec_registry16) do
        total16 += score_lima16(item)
        if id % 7 == 0 then
            labels16[#labels16 + 1] = describe_foxtrot16(item)
        end
    end

    while total16 > 1080 do
        total16 = total16 / 2 - 93
    end

    local function fold_quebec16(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "lima_" .. tostring(v % 16)
            acc = acc + (#key + v) % 108
        end
        return acc
    end

    total16 = fold_quebec16(total16, 1, 93)
    _G["result_quebec_16"] = { total = total16, labels = labels16 }
end
do
    type RomeoItem17 = { id: number, name: string, weight: number, tags: { string }? }
    local romeo_registry17: { [number]: RomeoItem17 } = {}
    local sierra_names17 = { "romeo", "sierra", "sierra", "romeo_sierra", "sierra_17" }

    local function make_romeo17(id: number, weight: number): RomeoItem17
        return {
            id = id,
            name = sierra_names17[(id % #sierra_names17) + 1],
            weight = weight * 81.125 + 30,
            tags = nil,
        }
    end

    local function score_sierra17(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 30
        else
            s = s + (item.weight - 81.125) / 161
        end
        return s
    end

    local function describe_sierra17(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 30 do
        local item = make_romeo17(id, id * 0.25)
        romeo_registry17[id] = item
        if score_sierra17(item) > 161 then
            romeo_registry17[id] = nil
        end
    end

    local total17 = 0
    local labels17: { string } = {}
    for id, item in pairs(romeo_registry17) do
        total17 += score_sierra17(item)
        if id % 7 == 0 then
            labels17[#labels17 + 1] = describe_sierra17(item)
        end
    end

    while total17 > 1610 do
        total17 = total17 / 2 - 30
    end

    local function fold_romeo17(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "sierra_" .. tostring(v % 16)
            acc = acc + (#key + v) % 161
        end
        return acc
    end

    total17 = fold_romeo17(total17, 1, 30)
    _G["result_romeo_17"] = { total = total17, labels = labels17 }
end
do
    type SierraItem18 = { id: number, name: string, weight: number, tags: { string }? }
    local sierra_registry18: { [number]: SierraItem18 } = {}
    local zulu_names18 = { "sierra", "zulu", "foxtrot", "sierra_zulu", "foxtrot_18" }

    local function make_sierra18(id: number, weight: number): SierraItem18
        return {
            id = id,
            name = zulu_names18[(id % #zulu_names18) + 1],
            weight = weight * 93.25 + 67,
            tags = nil,
        }
    end

    local function score_zulu18(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 67
        else
            s = s + (item.weight - 93.25) / 214
        end
        return s
    end

    local function describe_foxtrot18(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 67 do
        local item = make_sierra18(id, id * 0.25)
        sierra_registry18[id] = item
        if score_zulu18(item) > 214 then
            sierra_registry18[id] = nil
        end
    end

    local total18 = 0
    local labels18: { string } = {}
    for id, item in pairs(sierra_registry18) do
        total18 += score_zulu18(item)
        if id % 7 == 0 then
            labels18[#labels18 + 1] = describe_foxtrot18(item)
        end
    end

    while total18 > 2140 do
        total18 = total18 / 2 - 67
    end

    local function fold_sierra18(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "zulu_" .. tostring(v % 16)
            acc = acc + (#key + v) % 214
        end
        return acc
    end

    total18 = fold_sierra18(total18, 1, 67)
    _G["result_sierra_18"] = { total = total18, labels = labels18 }
end
do
    type TangoItem19 = { id: number, name: string, weight: number, tags: { string }? }
    local tango_registry19: { [number]: TangoItem19 } = {}
    local golf_names19 = { "tango", "golf", "sierra", "tango_golf", "sierra_19" }

    local function make_tango19(id: number, weight: number): TangoItem19
        return {
            id = id,
            name = golf_names19[(id % #golf_names19) + 1],
            weight = weight * 105.375 + 4,
            tags = nil,
        }
    end

    local function score_golf19(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 4
        else
            s = s + (item.weight - 105.375) / 17
        end
        return s
    end

    local function describe_sierra19(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 4 do
        local item = make_tango19(id, id * 0.25)
        tango_registry19[id] = item
        if score_golf19(item) > 17 then
            tango_registry19[id] = nil
        end
    end

    local total19 = 0
    local labels19: { string } = {}
    for id, item in pairs(tango_registry19) do
        total19 += score_golf19(item)
        if id % 7 == 0 then
            labels19[#labels19 + 1] = describe_sierra19(item)
        end
    end

    while total19 > 170 do
        total19 = total19 / 2 - 4
    end

    local function fold_tango19(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "golf_" .. tostring(v % 16)
            acc = acc + (#key + v) % 17
        end
        return acc
    end

    total19 = fold_tango19(total19, 1, 4)
    _G["result_tango_19"] = { total = total19, labels = labels19 }
end
do
    type UniformItem20 = { id: number, name: string, weight: number, tags: { string }? }
    local uniform_registry20: { [number]: UniformItem20 } = {}
    local november_names20 = { "uniform", "november", "foxtrot", "uniform_november", "foxtrot_20" }

    local function make_uniform20(id: number, weight: number): UniformItem20
        return {
            id = id,
            name = november_names20[(id % #november_names20) + 1],
            weight = weight * 117.5 + 41,
            tags = nil,
        }
    end

    local function score_november20(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 41
        else
            s = s + (item.weight - 117.5) / 70
        end
        return s
    end

    local function describe_foxtrot20(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 41 do
        local item = make_uniform20(id, id * 0.25)
        uniform_registry20[id] = item
        if score_november20(item) > 70 then
            uniform_registry20[id] = nil
        end
    end

    local total20 = 0
    local labels20: { string } = {}
    for id, item in pairs(uniform_registry20) do
        total20 += score_november20(item)
        if id % 7 == 0 then
            labels20[#labels20 + 1] = describe_foxtrot20(item)
        end
    end

    while total20 > 700 do
        total20 = total20 / 2 - 41
    end

    local function fold_uniform20(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "november_" .. tostring(v % 16)
            acc = acc + (#key + v) % 70
        end
        return acc
    end

    total20 = fold_uniform20(total20, 1, 41)
    _G["result_uniform_20"] = { total = total20, labels = labels20 }
end
do
    type VictorItem21 = { id: number, name: string, weight: number, tags: { string }? }
    local victor_registry21: { [number]: VictorItem21 } = {}
    local uniform_names21 = { "victor", "uniform", "sierra", "victor_uniform", "sierra_21" }

    local function make_victor21(id: number, weight: number): VictorItem21
        return {
            id = id,
            name = uniform_names21[(id % #uniform_names21) + 1],
            weight = weight * 4.625 + 78,
            tags = nil,
        }
    end

    local function score_uniform21(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 78
        else
            s = s + (item.weight - 4.625) / 123
        end
        return s
    end

    local function describe_sierra21(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 78 do
        local item = make_victor21(id, id * 0.25)
        victor_registry21[id] = item
        if score_uniform21(item) > 123 then
            victor_registry21[id] = nil
        end
    end

    local total21 = 0
    local labels21: { string } = {}
    for id, item in pairs(victor_registry21) do
        total21 += score_uniform21(item)
        if id % 7 == 0 then
            labels21[#labels21 + 1] = describe_sierra21(item)
        end
    end

    while total21 > 1230 do
        total21 = total21 / 2 - 78
    end

    local function fold_victor21(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "uniform_" .. tostring(v % 16)
            acc = acc + (#key + v) % 123
        end
        return acc
    end

    total21 = fold_victor21(total21, 1, 78)
    _G["result_victor_21"] = { total = total21, labels = labels21 }
end
do
    type WhiskeyItem22 = { id: number, name: string, weight: number, tags: { string }? }
    local whiskey_registry22: { [number]: WhiskeyItem22 } = {}
    local bravo_names22 = { "whiskey", "bravo", "foxtrot", "whiskey_bravo", "foxtrot_22" }

    local function make_whiskey22(id: number, weight: number): WhiskeyItem22
        return {
            id = id,
            name = bravo_names22[(id % #bravo_names22) + 1],
            weight = weight * 16.75 + 15,
            tags = nil,
        }
    end

    local function score_bravo22(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 15
        else
            s = s + (item.weight - 16.75) / 176
        end
        return s
    end

    local function describe_foxtrot22(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 15 do
        local item = make_whiskey22(id, id * 0.25)
        whiskey_registry22[id] = item
        if score_bravo22(item) > 176 then
            whiskey_registry22[id] = nil
        end
    end

    local total22 = 0
    local labels22: { string } = {}
    for id, item in pairs(whiskey_registry22) do
        total22 += score_bravo22(item)
        if id % 7 == 0 then
            labels22[#labels22 + 1] = describe_foxtrot22(item)
        end
    end

    while total22 > 1760 do
        total22 = total22 / 2 - 15
    end

    local function fold_whiskey22(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "bravo_" .. tostring(v % 16)
            acc = acc + (#key + v) % 176
        end
        return acc
    end

    total22 = fold_whiskey22(total22, 1, 15)
    _G["result_whiskey_22"] = { total = total22, labels = labels22 }
end
do
    type XrayItem23 = { id: number, name: string, weight: number, tags: { string }? }
    local xray_registry23: { [number]: XrayItem23 } = {}
    local india_names23 = { "xray", "india", "sierra", "xray_india", "sierra_23" }

    local function make_xray23(id: number, weight: number): XrayItem23
        return {
            id = id,
            name = india_names23[(id % #india_names23) + 1],
            weight = weight * 28.875 + 52,
            tags = nil,
        }
    end

    local function score_india23(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 52
        else
            s = s + (item.weight - 28.875) / 229
        end
        return s
    end

    local function describe_sierra23(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 52 do
        local item = make_xray23(id, id * 0.25)
        xray_registry23[id] = item
        if score_india23(item) > 229 then
            xray_registry23[id] = nil
        end
    end

    local total23 = 0
    local labels23: { string } = {}
    for id, item in pairs(xray_registry23) do
        total23 += score_india23(item)
        if id % 7 == 0 then
            labels23[#labels23 + 1] = describe_sierra23(item)
        end
    end

    while total23 > 2290 do
        total23 = total23 / 2 - 52
    end

    local function fold_xray23(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "india_" .. tostring(v % 16)
            acc = acc + (#key + v) % 229
        end
        return acc
    end

    total23 = fold_xray23(total23, 1, 52)
    _G["result_xray_23"] = { total = total23, labels = labels23 }
end
do
    type YankeeItem24 = { id: number, name: string, weight: number, tags: { string }? }
    local yankee_registry24: { [number]: YankeeItem24 } = {}
    local papa_names24 = { "yankee", "papa", "foxtrot", "yankee_papa", "foxtrot_24" }

    local function make_yankee24(id: number, weight: number): YankeeItem24
        return {
            id = id,
            name = papa_names24[(id % #papa_names24) + 1],
            weight = weight * 41.0 + 89,
            tags = nil,
        }
    end

    local function score_papa24(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 89
        else
            s = s + (item.weight - 41.0) / 32
        end
        return s
    end

    local function describe_foxtrot24(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 89 do
        local item = make_yankee24(id, id * 0.25)
        yankee_registry24[id] = item
        if score_papa24(item) > 32 then
            yankee_registry24[id] = nil
        end
    end

    local total24 = 0
    local labels24: { string } = {}
    for id, item in pairs(yankee_registry24) do
        total24 += score_papa24(item)
        if id % 7 == 0 then
            labels24[#labels24 + 1] = describe_foxtrot24(item)
        end
    end

    while total24 > 320 do
        total24 = total24 / 2 - 89
    end

    local function fold_yankee24(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "papa_" .. tostring(v % 16)
            acc = acc + (#key + v) % 32
        end
        return acc
    end

    total24 = fold_yankee24(total24, 1, 89)
    _G["result_yankee_24"] = { total = total24, labels = labels24 }
end
do
    type ZuluItem25 = { id: number, name: string, weight: number, tags: { string }? }
    local zulu_registry25: { [number]: ZuluItem25 } = {}
    local whiskey_names25 = { "zulu", "whiskey", "sierra", "zulu_whiskey", "sierra_25" }

    local function make_zulu25(id: number, weight: number): ZuluItem25
        return {
            id = id,
            name = whiskey_names25[(id % #whiskey_names25) + 1],
            weight = weight * 53.125 + 26,
            tags = nil,
        }
    end

    local function score_whiskey25(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 26
        else
            s = s + (item.weight - 53.125) / 85
        end
        return s
    end

    local function describe_sierra25(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 26 do
        local item = make_zulu25(id, id * 0.25)
        zulu_registry25[id] = item
        if score_whiskey25(item) > 85 then
            zulu_registry25[id] = nil
        end
    end

    local total25 = 0
    local labels25: { string } = {}
    for id, item in pairs(zulu_registry25) do
        total25 += score_whiskey25(item)
        if id % 7 == 0 then
            labels25[#labels25 + 1] = describe_sierra25(item)
        end
    end

    while total25 > 850 do
        total25 = total25 / 2 - 26
    end

    local function fold_zulu25(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "whiskey_" .. tostring(v % 16)
            acc = acc + (#key + v) % 85
        end
        return acc
    end

    total25 = fold_zulu25(total25, 1, 26)
    _G["result_zulu_25"] = { total = total25, labels = labels25 }
end
do
    type AlphaItem26 = { id: number, name: string, weight: number, tags: { string }? }
    local alpha_registry26: { [number]: AlphaItem26 } = {}
    local delta_names26 = { "alpha", "delta", "foxtrot", "alpha_delta", "foxtrot_26" }

    local function make_alpha26(id: number, weight: number): AlphaItem26
        return {
            id = id,
            name = delta_names26[(id % #delta_names26) + 1],
            weight = weight * 65.25 + 63,
            tags = nil,
        }
    end

    local function score_delta26(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 63
        else
            s = s + (item.weight - 65.25) / 138
        end
        return s
    end

    local function describe_foxtrot26(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 63 do
        local item = make_alpha26(id, id * 0.25)
        alpha_registry26[id] = item
        if score_delta26(item) > 138 then
            alpha_registry26[id] = nil
        end
    end

    local total26 = 0
    local labels26: { string } = {}
    for id, item in pairs(alpha_registry26) do
        total26 += score_delta26(item)
        if id % 7 == 0 then
            labels26[#labels26 + 1] = describe_foxtrot26(item)
        end
    end

    while total26 > 1380 do
        total26 = total26 / 2 - 63
    end

    local function fold_alpha26(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "delta_" .. tostring(v % 16)
            acc = acc + (#key + v) % 138
        end
        return acc
    end

    total26 = fold_alpha26(total26, 1, 63)
    _G["result_alpha_26"] = { total = total26, labels = labels26 }
end
do
    type BravoItem27 = { id: number, name: string, weight: number, tags: { string }? }
    local bravo_registry27: { [number]: BravoItem27 } = {}
    local kilo_names27 = { "bravo", "kilo", "sierra", "bravo_kilo", "sierra_27" }

    local function make_bravo27(id: number, weight: number): BravoItem27
        return {
            id = id,
            name = kilo_names27[(id % #kilo_names27) + 1],
            weight = weight * 77.375 + 100,
            tags = nil,
        }
    end

    local function score_kilo27(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 100
        else
            s = s + (item.weight - 77.375) / 191
        end
        return s
    end

    local function describe_sierra27(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 100 do
        local item = make_bravo27(id, id * 0.25)
        bravo_registry27[id] = item
        if score_kilo27(item) > 191 then
            bravo_registry27[id] = nil
        end
    end

    local total27 = 0
    local labels27: { string } = {}
    for id, item in pairs(bravo_registry27) do
        total27 += score_kilo27(item)
        if id % 7 == 0 then
            labels27[#labels27 + 1] = describe_sierra27(item)
        end
    end

    while total27 > 1910 do
        total27 = total27 / 2 - 100
    end

    local function fold_bravo27(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "kilo_" .. tostring(v % 16)
            acc = acc + (#key + v) % 191
        end
        return acc
    end

    total27 = fold_bravo27(total27, 1, 100)
    _G["result_bravo_27"] = { total = total27, labels = labels27 }
end
do
    type CharlieItem28 = { id: number, name: string, weight: number, tags: { string }? }
    local charlie_registry28: { [number]: CharlieItem28 } = {}
    local romeo_names28 = { "charlie", "romeo", "foxtrot", "charlie_romeo", "foxtrot_28" }

    local function make_charlie28(id: number, weight: number): CharlieItem28
        return {
            id = id,
            name = romeo_names28[(id % #romeo_names28) + 1],
            weight = weight * 89.5 + 37,
            tags = nil,
        }
    end

    local function score_romeo28(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 37
        else
            s = s + (item.weight - 89.5) / 244
        end
        return s
    end

    local function describe_foxtrot28(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 37 do
        local item = make_charlie28(id, id * 0.25)
        charlie_registry28[id] = item
        if score_romeo28(item) > 244 then
            charlie_registry28[id] = nil
        end
    end

    local total28 = 0
    local labels28: { string } = {}
    for id, item in pairs(charlie_registry28) do
        total28 += score_romeo28(item)
        if id % 7 == 0 then
            labels28[#labels28 + 1] = describe_foxtrot28(item)
        end
    end

    while total28 > 2440 do
        total28 = total28 / 2 - 37
    end

    local function fold_charlie28(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "romeo_" .. tostring(v % 16)
            acc = acc + (#key + v) % 244
        end
        return acc
    end

    total28 = fold_charlie28(total28, 1, 37)
    _G["result_charlie_28"] = { total = total28, labels = labels28 }
end
do
    type DeltaItem29 = { id: number, name: string, weight: number, tags: { string }? }
    local delta_registry29: { [number]: DeltaItem29 } = {}
    local yankee_names29 = { "delta", "yankee", "sierra", "delta_yankee", "sierra_29" }

    local function make_delta29(id: number, weight: number): DeltaItem29
        return {
            id = id,
            name = yankee_names29[(id % #yankee_names29) + 1],
            weight = weight * 101.625 + 74,
            tags = nil,
        }
    end

    local function score_yankee29(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 74
        else
            s = s + (item.weight - 101.625) / 47
        end
        return s
    end

    local function describe_sierra29(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 74 do
        local item = make_delta29(id, id * 0.25)
        delta_registry29[id] = item
        if score_yankee29(item) > 47 then
            delta_registry29[id] = nil
        end
    end

    local total29 = 0
    local labels29: { string } = {}
    for id, item in pairs(delta_registry29) do
        total29 += score_yankee29(item)
        if id % 7 == 0 then
            labels29[#labels29 + 1] = describe_sierra29(item)
        end
    end

    while total29 > 470 do
        total29 = total29 / 2 - 74
    end

    local function fold_delta29(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "yankee_" .. tostring(v % 16)
            acc = acc + (#key + v) % 47
        end
        return acc
    end

    total29 = fold_delta29(total29, 1, 74)
    _G["result_delta_29"] = { total = total29, labels = labels29 }
end
do
    type EchoItem30 = { id: number, name: string, weight: number, tags: { string }? }
    local echo_registry30: { [number]: EchoItem30 } = {}
    local foxtrot_names30 = { "echo", "foxtrot", "foxtrot", "echo_foxtrot", "foxtrot_30" }

    local function make_echo30(id: number, weight: number): EchoItem30
        return {
            id = id,
            name = foxtrot_names30[(id % #foxtrot_names30) + 1],
            weight = weight * 113.75 + 11,
            tags = nil,
        }
    end

    local function score_foxtrot30(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 11
        else
            s = s + (item.weight - 113.75) / 100
        end
        return s
    end

    local function describe_foxtrot30(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 11 do
        local item = make_echo30(id, id * 0.25)
        echo_registry30[id] = item
        if score_foxtrot30(item) > 100 then
            echo_registry30[id] = nil
        end
    end

    local total30 = 0
    local labels30: { string } = {}
    for id, item in pairs(echo_registry30) do
        total30 += score_foxtrot30(item)
        if id % 7 == 0 then
            labels30[#labels30 + 1] = describe_foxtrot30(item)
        end
    end

    while total30 > 1000 do
        total30 = total30 / 2 - 11
    end

    local function fold_echo30(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "foxtrot_" .. tostring(v % 16)
            acc = acc + (#key + v) % 100
        end
        return acc
    end

    total30 = fold_echo30(total30, 1, 11)
    _G["result_echo_30"] = { total = total30, labels = labels30 }
end
do
    type FoxtrotItem31 = { id: number, name: string, weight: number, tags: { string }? }
    local foxtrot_registry31: { [number]: FoxtrotItem31 } = {}
    local mike_names31 = { "foxtrot", "mike", "sierra", "foxtrot_mike", "sierra_31" }

    local function make_foxtrot31(id: number, weight: number): FoxtrotItem31
        return {
            id = id,
            name = mike_names31[(id % #mike_names31) + 1],
            weight = weight * 0.875 + 48,
            tags = nil,
        }
    end

    local function score_mike31(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 48
        else
            s = s + (item.weight - 0.875) / 153
        end
        return s
    end

    local function describe_sierra31(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 48 do
        local item = make_foxtrot31(id, id * 0.25)
        foxtrot_registry31[id] = item
        if score_mike31(item) > 153 then
            foxtrot_registry31[id] = nil
        end
    end

    local total31 = 0
    local labels31: { string } = {}
    for id, item in pairs(foxtrot_registry31) do
        total31 += score_mike31(item)
        if id % 7 == 0 then
            labels31[#labels31 + 1] = describe_sierra31(item)
        end
    end

    while total31 > 1530 do
        total31 = total31 / 2 - 48
    end

    local function fold_foxtrot31(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "mike_" .. tostring(v % 16)
            acc = acc + (#key + v) % 153
        end
        return acc
    end

    total31 = fold_foxtrot31(total31, 1, 48)
    _G["result_foxtrot_31"] = { total = total31, labels = labels31 }
end
do
    type GolfItem32 = { id: number, name: string, weight: number, tags: { string }? }
    local golf_registry32: { [number]: GolfItem32 } = {}
    local tango_names32 = { "golf", "tango", "foxtrot", "golf_tango", "foxtrot_32" }

    local function make_golf32(id: number, weight: number): GolfItem32
        return {
            id = id,
            name = tango_names32[(id % #tango_names32) + 1],
            weight = weight * 13.0 + 85,
            tags = nil,
        }
    end

    local function score_tango32(item: { id: number, name: string, weight: number }): number
        local s = item.weight * 0.5
        if item.id % 3 == 0 then
            s += item.id * 1.5
        elseif item.id % 5 == 0 then
            s -= 85
        else
            s = s + (item.weight - 13.0) / 206
        end
        return s
    end

    local function describe_foxtrot32(item: { id: number, name: string, weight: number }): string
        local parts = {}
        for k = 1, 3 do
            parts[k] = string.format("%s:%d:%.2f", item.name, item.id + k, item.weight)
        end
        return table.concat(parts, "|")
    end

    for id = 1, 85 do
        local item = make_golf32(id, id * 0.25)
        golf_registry32[id] = item
        if score_tango32(item) > 206 then
            golf_registry32[id] = nil
        end
    end

    local total32 = 0
    local labels32: { string } = {}
    for id, item in pairs(golf_registry32) do
        total32 += score_tango32(item)
        if id % 7 == 0 then
            labels32[#labels32 + 1] = describe_foxtrot32(item)
        end
    end

    while total32 > 2060 do
        total32 = total32 / 2 - 85
    end

    local function fold_golf32(acc: number, lo: number, hi: number): number
        for v = lo, hi do
            local key = "tango_" .. tostring(v % 16)
            acc = acc + (#key + v) % 206
        end
        return acc
    end

    total32 = fold_golf32(total32, 1, 85)
    _G["result_golf_32"] = { total = total32, labels = labels32 }
end
return "done"
