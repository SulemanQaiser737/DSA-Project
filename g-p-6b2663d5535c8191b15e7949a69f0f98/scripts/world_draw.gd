extends Node2D
## Small generated backdrop and ground; all shapes are easy to replace with real art.

const LEVEL_WIDTH: float = 7800.0


func _draw() -> void:
	draw_rect(Rect2(-1000.0, 0.0, LEVEL_WIDTH + 2000.0, 720.0), Color("263c59"))
	draw_rect(Rect2(-1000.0, 0.0, LEVEL_WIDTH + 2000.0, 350.0), Color("334f70"))

	# Blocky clouds provide scale without adding texture assets.
	for cloud_x in range(-500, 7600, 620):
		var cloud_y: float = 95.0 + float((cloud_x / 620) % 3) * 34.0
		draw_rect(Rect2(cloud_x, cloud_y, 92.0, 18.0), Color("627e9b", 0.65))
		draw_rect(Rect2(cloud_x + 22.0, cloud_y - 13.0, 47.0, 13.0), Color("627e9b", 0.65))

	# Distant silhouettes.
	for building_x in range(-500, 7600, 260):
		var building_height: float = 72.0 + float((building_x / 260 * 37) % 125)
		draw_rect(Rect2(building_x, 500.0 - building_height, 150.0, building_height), Color("27374f"))
		for window_x in range(building_x + 18, building_x + 132, 34):
			draw_rect(Rect2(window_x, 500.0 - building_height + 22.0, 8.0, 10.0), Color("8092a3", 0.34))
