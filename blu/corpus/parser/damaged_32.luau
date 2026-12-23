	assert(#generateClearedTable(10, 10) == 0, "table array part should be empty (had both)")

	assert(next(generateClearedTable(0, 0)) == nil, "table hash part should stay empty")
	assert(next(generateClearedTable(10, 0)) == nil, "table hash part should be empty (had array)")
	assert(next(generateClearedTable(0, 10))