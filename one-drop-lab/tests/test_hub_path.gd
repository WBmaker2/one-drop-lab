extends SceneTree

func _init() -> void:
	# A simple open grid.
	var path := HubPath.find_path(Vector2i(0, 0), Vector2i(2, 0), [], 3, 3)
	assert(not path.is_empty(), "open path should exist")
	assert(path[-1] == Vector2i(2, 0), "path should end at the goal")
	assert(path.size() == 2, "path should take two steps")

	# A wall with no gap.
	var walled := [Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, 2)]
	assert(HubPath.find_path(Vector2i(0, 0), Vector2i(2, 2), walled, 3, 3).is_empty(), "walled path should not exist")

	# Adjacent detection.
	assert(HubLayout.is_adjacent(Vector2i(1, 1), Vector2i(1, 2)), "orthogonal cells are adjacent")
	assert(not HubLayout.is_adjacent(Vector2i(1, 1), Vector2i(2, 2)), "diagonal cells are not adjacent")

	# The real hub layout: every guest must have a reachable adjacent cell,
	# and no blocked cell may be out of bounds or overlap another blocker.
	var blocked := HubLayout.blocked_cells()
	var seen := {}
	for cell in blocked:
		assert(HubLayout.in_bounds(cell), "blocked cell out of bounds: %s" % cell)
		assert(not seen.has(cell), "duplicate blocked cell: %s" % cell)
		seen[cell] = true
	for i in HubLayout.GUEST_CELLS.size():
		var guest: Vector2i = HubLayout.GUEST_CELLS[i]
		assert(HubLayout.in_bounds(guest), "guest cell out of bounds: %s" % guest)
		if HubLayout.is_adjacent(HubLayout.START_CELL, guest):
			continue
		var route := HubPath.find_path_to_adjacent(HubLayout.START_CELL, guest, blocked)
		assert(not route.is_empty(), "guest %d is unreachable from start" % i)
		for step in route:
			assert(not blocked.has(step), "route steps through a blocked cell: %s" % step)
		assert(HubLayout.is_adjacent(route[-1], guest), "route does not end next to guest %d" % i)

	print("HUB_PATH_TESTS_OK")
	quit()
