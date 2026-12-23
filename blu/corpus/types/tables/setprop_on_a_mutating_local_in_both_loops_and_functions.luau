
        local _ = 5

        while (_) do
            _._ = nil
            function _()
                _ = nil
            end
        end
    