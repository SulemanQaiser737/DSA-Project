extends TileMapLayer
## Builds the level's simple atlas and tile layout at startup.

const TILE_SIZE := 32
const LEVEL_COLUMNS := 164
const GROUND_ROW := 19


func _ready() -> void:
	_build_tileset()
	_build_layout()


func _build_tileset() -> void:
	var image := Image.create(TILE_SIZE * 3, TILE_SIZE, false, Image.FORMAT_RGBA8)
	for x in range(TILE_SIZE * 3):
		var tile_kind: int = floori(float(x) / TILE_SIZE)
		for y in range(TILE_SIZE):
			var color: Color
			match tile_kind:
				0:
					color = Color("67503f")
					if y < 7:
						color = Color("849e55") if y < 4 else Color("6d8a48")
					elif (x + y * 3) % 13 < 3:
						color = Color("775a45")
				1:
					color = Color("634b3d")
					if (x * 3 + y * 5) % 19 < 3:
						color = Color("795c48")
				2:
					color = Color("586777")
					if y < 6:
						color = Color("a3b96c") if y < 3 else Color("7c9757")
					elif y % 8 == 0:
						color = Color("718394")
			image.set_pixel(x, y, color)

	var tile_set_resource := TileSet.new()
	tile_set_resource.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)

	var atlas := TileSetAtlasSource.new()
	atlas.texture = ImageTexture.create_from_image(image)
	atlas.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)
	for tile_x in range(3):
		var atlas_coords := Vector2i(tile_x, 0)
		atlas.create_tile(atlas_coords)

	tile_set_resource.add_source(atlas, 1)
	tile_set = tile_set_resource


func _build_layout() -> void:
	clear()
	# The breaks are intentional jump gaps; the landings are wide enough for a running jump.
	var ground_spans: Array[Vector2i] = [
		Vector2i(0, 25), Vector2i(31, 64),
		Vector2i(69, 112), Vector2i(118, LEVEL_COLUMNS - 1)
	]
	for span in ground_spans:
		for x in range(span.x, span.y + 1):
			for y in range(GROUND_ROW, 23):
				var tile_id: int = 0 if y == GROUND_ROW else 1
				set_cell(Vector2i(x, y), 1, Vector2i(tile_id, 0))

	# Raised ledges give the player alternate routes and enemies firing positions.
	var platforms: Array[Vector3i] = [
		Vector3i(14, 21, 14), Vector3i(35, 43, 16),
		Vector3i(55, 61, 13), Vector3i(76, 83, 15),
		Vector3i(94, 104, 11), Vector3i(126, 134, 14)
	]
	for platform in platforms:
		for x in range(platform.x, platform.y + 1):
			set_cell(Vector2i(x, platform.z), 1, Vector2i(2, 0))
