
--!strict
local queue = require("core/queue")

type Job = {
    body: string,
}

local options: queue.QueueOptions<Job> = {
    handle = function(lease: queue.Lease<Job>)
        local _: string = lease.value.body
    end,
}

local q = queue.define(options)
local _: Job = q.value
