extends Node2D
## Oversized block-built placeholder art for the end boss.

@onready var boss: EndBoss = get_parent() as EndBoss


func _draw() -> void:
	if boss == null:
		return
	var phase_color: Color
	match boss.phase:
		2:
			phase_color = Color("b86a3f")
		3:
			phase_color = Color("c34b42")
		_:
			phase_color = Color("62717a")
	if boss.hit_flash_timer > 0.0:
		phase_color = Color("fff0c5")
	var facing: float = float(boss.facing)

	# Feet, armored body, shoulders, and a heavy forward cannon.
	draw_rect(Rect2(-50.0, -28.0, 38.0, 28.0), Color("30383b"))
	draw_rect(Rect2(12.0, -28.0, 38.0, 28.0), Color("30383b"))
	draw_rect(Rect2(-67.0, -103.0, 134.0, 79.0), phase_color)
	draw_rect(Rect2(-82.0, -91.0, 30.0, 52.0), Color("47565d"))
	draw_rect(Rect2(52.0, -91.0, 30.0, 52.0), Color("47565d"))
	draw_rect(Rect2(-36.0, -142.0, 72.0, 40.0), Color("a58e69"))
	draw_rect(Rect2(-26.0, -131.0, 52.0, 10.0), Color("f2d577"))
	draw_circle(Vector2(0.0, -76.0), 13.0, Color("df5748"))
	var cannon_start := Vector2(34.0 * facing, -75.0)
	var cannon_end := cannon_start + Vector2(68.0 * facing, 0.0)
	draw_line(cannon_start, cannon_end, Color("29373c"), 20.0, false)
	draw_line(cannon_start, cannon_end, Color("9ba7a2"), 8.0, false)
	for bolt in [-53.0, 44.0]:
		draw_circle(Vector2(bolt, -51.0), 5.0, Color("f3d779"))
