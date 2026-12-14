class_name HubLayout
extends RefCounted

## Shared layout data for the hub screen and the pathfinding tests.
## Keep guest/obstacle cells in one place so movement and tests cannot drift.

const COLS := 12
const ROWS := 6
const CELL := 64
const START_CELL := Vector2i(5, 4)

const GUEST_CELLS := [
	Vector2i(2, 1),
	Vector2i(5, 1),
	Vector2i(8, 1),
	Vector2i(4, 3),
	Vector2i(7, 3),
]

const GUEST_CELLS_CH2 := [
	Vector2i(2, 1),
	Vector2i(5, 1),
	Vector2i(8, 1),
]

## Bushes, a rock, and a two-cell pond. None of these may cut off a guest.
const OBSTACLE_CELLS := [
	Vector2i(2, 2),
	Vector2i(3, 2),
	Vector2i(6, 2),
	Vector2i(9, 4),
	Vector2i(10, 4),
]

const POND_ORIGIN := Vector2i(9, 4)
const POND_SIZE := Vector2i(2, 1)


static func in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < COLS and cell.y < ROWS


static func is_adjacent(a: Vector2i, b: Vector2i) -> bool:
	return absi(a.x - b.x) + absi(a.y - b.y) == 1


static func guest_cells(chapter: int = 1) -> Array:
	if chapter == 2:
		return GUEST_CELLS_CH2
	return GUEST_CELLS


static func blocked_cells(chapter: int = 1) -> Array:
	var blocked: Array = []
	blocked.append_array(guest_cells(chapter))
	blocked.append_array(OBSTACLE_CELLS)
	return blocked
