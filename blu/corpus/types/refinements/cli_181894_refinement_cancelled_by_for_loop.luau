
        --!strict
        type LightingChanger = { [string]: number, Instances: LightingChanger }

        local lightingChangers: { LightingChanger } = nil :: any

        local closestChanger: LightingChanger?
        if #lightingChangers == 1 then
            closestChanger = lightingChangers[1]
        end
        if closestChanger == nil then
            return
        end

        for _, _ in closestChanger do
        end

        local _ = closestChanger.Instances
    