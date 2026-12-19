extends Node2D
## Builds solid ground and platform bodies that match the decorative tilemap cells.

const TILE_SIZE: float = 32.0
const GROUND_TOP_ROW: int = 19
const GROUND_BOTTOM_ROW: int = 23
const GROUND_SPANS: Array[Vector2i] = [
	Vector2i(0, 25), Vector2i(31, 64),
	Vector2i(69, 112), Vector2i(118, 163)
]
const PLATFORM_SPANS: Array[Vector3i] = [
	Vector3i(14, 21, 14), Vector3i(35, 43, 16),
	Vector3i(55, 61, 13), Vector3i(76, 83, 15),
	Vector3i(94, 104, 11), Vector3i(126, 134, 14)
]


func _ready() -> void:
	for span in GROUND_SPANS:
		_add_solid_span(span.x, span.y, GROUND_TOP_ROW, GROUND_BOTTOM_ROW - GROUND_TOP_ROW)
	for platform in PLATFORM_SPANS:
		_add_solid_span(platform.x, platform.y, platform.z, 1)


func _add_solid_span(first_cell: int, last_cell: int, row: int, row_count: int) -> void:
	var left_edge: float = float(first_cell) * TILE_SIZE
	var right_edge: float = float(last_cell + 1) * TILE_SIZE
	var top_edge: float = float(row) * TILE_SIZE
	var bottom_edge: float = float(row + row_count) * TILE_SIZE
	var body := StaticBody2D.new()
	body.collision_layer = 1
	# Include the player/tank (2), enemies (4), and projectiles (8). Their own
	# masks include the world layer (1), so all level actors meet this solid.
	body.collision_mask = 2 | 4 | 8
	body.position = Vector2((left_edge + right_edge) * 0.5, (top_edge + bottom_edge) * 0.5)
	var collision := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(right_edge - left_edge, bottom_edge - top_edge)
	collision.shape = rectangle
	body.add_child(collision)
	add_child(body)
