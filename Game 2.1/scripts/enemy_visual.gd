extends Node2D
## Pixel-block placeholder sprites for the three enemy archetypes.

@onready var enemy: Enemy = get_parent() as Enemy


func _draw() -> void:
	if enemy == null:
		return
	var facing: float = float(enemy.facing)
	var flash: bool = enemy.hit_flash_timer > 0.0
	var jacket := Color("f4d9ad") if flash else Color("a24e42")
	var armor := Color("fff2d7") if flash else Color("54616e")

	match enemy.enemy_kind:
		"turret":
			draw_rect(Rect2(-22.0, -15.0, 44.0, 20.0), armor)
			draw_rect(Rect2(-17.0, -28.0, 34.0, 17.0), Color("65788a"))
			var barrel_end := enemy.aim_direction * 31.0
			draw_line(Vector2.ZERO, barrel_end, Color("26313d"), 8.0, false)
			draw_circle(Vector2.ZERO, 7.0, Color("c4cfaa"))
		"charger":
			draw_rect(Rect2(-16.0, -33.0, 32.0, 29.0), Color("804b36") if not flash else jacket)
			draw_rect(Rect2(-13.0, -48.0, 26.0, 16.0), Color("c59b64"))
			draw_rect(Rect2(-17.0, -10.0, 34.0, 8.0), Color("333b40"))
			draw_rect(Rect2(facing * 8.0 - 3.0, -43.0, 6.0, 4.0), Color("ffe08b"))
		_:
			draw_rect(Rect2(-12.0, -30.0, 24.0, 24.0), jacket)
			draw_rect(Rect2(-13.0, -43.0, 26.0, 15.0), Color("d3a676"))
			draw_rect(Rect2(-13.0, -45.0, 26.0, 5.0), Color("334356"))
			draw_rect(Rect2(-11.0, -7.0, 8.0, 8.0), Color("283543"))
			draw_rect(Rect2(3.0, -7.0, 8.0, 8.0), Color("283543"))
			draw_line(Vector2(facing * 8.0, -25.0), Vector2(facing * 28.0, -25.0), Color("293745"), 5.0, false)
