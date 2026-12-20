extends RefCounted
## Fills animation names that are not already present in the player's SpriteFrames.

const MAIN_SHEET: Texture2D = preload("res://Sprites/spritesheet.png")
const ACTION_SHEET: Texture2D = preload("res://Sprites/hurt .png")
const MAIN_CELL_SIZE := Vector2i(65, 68)
const ACTION_CELL_SIZE := Vector2i(76, 68)


static func ensure_animations(frames: SpriteFrames) -> void:
	# Keep animations the user set up in the scene and slice only missing clips
	# from the labeled sheets, including walk, crouch, grenade, and death.
	_add_if_missing(frames, &"idle", MAIN_SHEET, MAIN_CELL_SIZE, [
		Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0),
		Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1),
	], 8.0, true)
	_add_if_missing(frames, &"move", MAIN_SHEET, MAIN_CELL_SIZE, [
		Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2),
		Vector2i(0, 3), Vector2i(1, 3), Vector2i(2, 3),
	], 12.0, true)
	_add_if_missing(frames, &"run", MAIN_SHEET, MAIN_CELL_SIZE, [
		Vector2i(0, 4), Vector2i(1, 4), Vector2i(2, 4), Vector2i(3, 4),
		Vector2i(0, 5), Vector2i(1, 5), Vector2i(2, 5), Vector2i(3, 5),
	], 14.0, true)
	_add_if_missing(frames, &"crouch", MAIN_SHEET, MAIN_CELL_SIZE, [
		Vector2i(0, 4),
	], 1.0, true)
	_add_if_missing(frames, &"shoot", MAIN_SHEET, MAIN_CELL_SIZE, [
		Vector2i(1, 6), Vector2i(2, 6), Vector2i(3, 6), Vector2i(0, 7),
		Vector2i(3, 7), Vector2i(0, 8), Vector2i(1, 8), Vector2i(2, 8),
	], 24.0, false)

	_add_if_missing(frames, &"grenade", ACTION_SHEET, ACTION_CELL_SIZE, [
		Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0),
		Vector2i(4, 0), Vector2i(5, 0), Vector2i(6, 0),
	], 12.0, false)
	_add_if_missing(frames, &"slash", ACTION_SHEET, ACTION_CELL_SIZE, [
		Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1),
	], 16.0, false)
	_add_if_missing(frames, &"hurt", ACTION_SHEET, ACTION_CELL_SIZE, [
		Vector2i(5, 1), Vector2i(6, 1), Vector2i(7, 1),
	], 16.0, false)
	_add_if_missing(frames, &"dead", ACTION_SHEET, ACTION_CELL_SIZE, [
		Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2), Vector2i(4, 2),
	], 8.0, false)


static func _add_if_missing(
		frames: SpriteFrames,
		animation_name: StringName,
		atlas: Texture2D,
		cell_size: Vector2i,
		cells: Array[Vector2i],
		fps: float,
		loops: bool) -> void:
	if frames.has_animation(animation_name):
		return
	frames.add_animation(animation_name)
	frames.set_animation_speed(animation_name, fps)
	frames.set_animation_loop(animation_name, loops)
	for cell in cells:
		var frame := AtlasTexture.new()
		frame.atlas = atlas
		frame.region = Rect2(
			float(cell.x * cell_size.x),
			float(cell.y * cell_size.y),
			float(cell_size.x),
			float(cell_size.y))
		frames.add_frame(animation_name, frame)
