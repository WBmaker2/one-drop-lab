class_name HubPath
extends RefCounted

## Small BFS helper for the 12x6 hub. The path excludes the start cell and
## includes the goal cell. Blocked cells are always avoided.

const DIRS := [
	Vector2i(0, -1),
	Vector2i(1, 0),
	Vector2i(0, 1),
	Vector2i(-1, 0),
]


static func find_path(start: Vector2i, goal: Vector2i, blocked: Array, cols: int = HubLayout.COLS, rows: int = HubLayout.ROWS) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if start == goal:
		return out
	var blocked_set := {}
	for cell in blocked:
		blocked_set[cell] = true
	if blocked_set.has(goal):
		return out
	var queue: Array[Vector2i] = [start]
	var prev := {}
	var visited := {start: true}
	var head := 0
	while head < queue.size():
		var current := queue[head]
		head += 1
		for d in DIRS:
			var nxt: Vector2i = current + d
			if nxt.x < 0 or nxt.y < 0 or nxt.x >= cols or nxt.y >= rows:
				continue
			if visited.has(nxt) or blocked_set.has(nxt):
				continue
			visited[nxt] = true
			prev[nxt] = current
			if nxt == goal:
				var step := nxt
				while step != start:
					out.push_front(step)
					step = prev[step]
				return out
			queue.append(nxt)
	return out


static func find_path_to_adjacent(start: Vector2i, target: Vector2i, blocked: Array, cols: int = HubLayout.COLS, rows: int = HubLayout.ROWS) -> Array[Vector2i]:
	var best: Array[Vector2i] = []
	if HubLayout.is_adjacent(start, target):
		return best
	var blocked_set := {}
	for cell in blocked:
		blocked_set[cell] = true
	for d in DIRS:
		var candidate: Vector2i = target + d
		if candidate.x < 0 or candidate.y < 0 or candidate.x >= cols or candidate.y >= rows:
			continue
		if blocked_set.has(candidate):
			continue
		var path := find_path(start, candidate, blocked, cols, rows)
		if path.is_empty():
			continue
		if best.is_empty() or path.size() < best.size():
			best = path
	return best
