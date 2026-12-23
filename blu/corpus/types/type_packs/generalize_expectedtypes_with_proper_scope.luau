
        local function f<TResult>(fn: () -> ...TResult): () -> ...TResult
            return function()
            end
        end
    