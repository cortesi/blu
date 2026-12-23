local note: string? = args.note
return args.name .. (note or "") .. tostring(args.visits + 1)
