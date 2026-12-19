extends Node2D
## Shape-drawn placeholder soldier. Replace this node with animated sprites later.

@onready var player: CharacterBody2D = get_parent() as CharacterBody2D

const NAVY := Color("24334d")
const BLUE := Color("3886a8")
const SKIN := Color("f0bb83")
const BOOT := Color("252b3a")
const GUN := Color("8fa6b7")


func _draw() -> void:
	if player == null:
		return
	var direction: float = float(player.facing)
	var crouched: bool = player.is_crouching
	var body_y: float = -25.0 if crouched else -34.0
	var head_y: float = -39.0 if crouched else -48.0
	var body_size := Vector2(30.0, 19.0) if crouched else Vector2(22.0, 26.0)
	var leg_y: float = -7.0 if crouched else -11.0
	var leg_size := Vector2(9.0, 8.0) if crouched else Vector2(8.0, 12.0)
	var weapon_y: float = -20.0 if crouched else -30.0

	# Boots and legs.
	draw_rect(Rect2(Vector2(-11.0, leg_y), leg_size, Vector2(0.0, 0.0)), NAVY)
	draw_rect(Rect2(Vector2(2.0, leg_y), leg_size, Vector2(0.0, 0.0)), NAVY)
	draw_rect(Rect2(Vector2(-13.0, -2.0), Vector2(12.0, 4.0)), BOOT)
	draw_rect(Rect2(Vector2(0.0, -2.0), Vector2(12.0, 4.0)), BOOT)

	# Jacket, head, and bandana.
	draw_rect(Rect2(Vector2(-body_size.x * 0.5, body_y), body_size), BLUE)
	draw_rect(Rect2(Vector2(-8.0, head_y), Vector2(16.0, 13.0)), SKIN)
	draw_rect(Rect2(Vector2(-9.0, head_y), Vector2(18.0, 4.0)), Color("bf4e45"))
	draw_rect(Rect2(Vector2(-7.0, body_y + 5.0), Vector2(14.0, 3.0)), Color("d4c27b"))

	# Pistol points toward the facing direction or along the selected aim angle.
	var aim: int = player.aim_vertical
	var barrel_start := Vector2(direction * 7.0, weapon_y)
	var aim_offset: float = -13.0 if aim < 0 else (7.0 if aim > 0 else 0.0)
	var weapon_length: float = 22.0
	if player.current_weapon == "machine_gun":
		weapon_length = 27.0
		draw_rect(Rect2(Vector2(direction * 7.0 - 5.0, weapon_y - 7.0), Vector2(13.0, 12.0)), Color("586c78"))
	elif player.current_weapon == "shotgun":
		weapon_length = 29.0
		draw_rect(Rect2(Vector2(direction * 8.0 - 6.0, weapon_y - 6.0), Vector2(15.0, 10.0)), Color("805a3a"))
	elif player.current_weapon == "flamethrower":
		weapon_length = 25.0
		draw_rect(Rect2(Vector2(direction * 7.0 - 6.0, weapon_y - 8.0), Vector2(16.0, 14.0)), Color("69714a"))
	var barrel_end := barrel_start + Vector2(direction * weapon_length, aim_offset)
	draw_line(barrel_start, barrel_end, GUN, 5.0, false)
	draw_rect(Rect2(Vector2(direction * 8.0 - 4.0, weapon_y - 4.0), Vector2(9.0, 7.0)), NAVY)

	if player.is_shooting():
		var flash_position := barrel_end + Vector2(direction * 3.0, 0.0)
		draw_rect(Rect2(flash_position - Vector2(3.0, 3.0), Vector2(6.0, 6.0)), Color("ffd66e"))
	if player.knife_timer > 0.0:
		draw_line(Vector2(direction * 10.0, -20.0), Vector2(direction * 42.0, -28.0), Color("e8edf0"), 4.0, false)
