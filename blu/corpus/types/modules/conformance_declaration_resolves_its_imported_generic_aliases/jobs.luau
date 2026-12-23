
--!strict
local queue = require("core/queue")

type Job = {
    body: string,
}

return queue.handler(function(job: Job)
    local _: string = job.body
end)
