extends Control
## Shared layout for game-over and level-complete results.

@export var victory: bool = false
@export var final_score: int = 0
@export var high_score: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0.015, 0.025, 0.045, 0.84)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -250.0
	panel.offset_right = 250.0
	panel.offset_top = -220.0
	panel.offset_bottom = 220.0
	var style := StyleBoxFlat.new()
	style.bg_color = Color("273847")
	style.border_color = Color("7b8981")
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 34.0
	style.content_margin_right = 34.0
	style.content_margin_top = 30.0
	style.content_margin_bottom = 30.0
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	var title := Label.new()
	title.text = "MISSION COMPLETE" if victory else "GAME OVER"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 33)
	title.add_theme_color_override("font_color", Color("f4d178"))
	box.add_child(title)
	var score_label := Label.new()
	score_label.text = "SCORE  %06d" % final_score
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score_label.add_theme_font_size_override("font_size", 24)
	box.add_child(score_label)
	var high_label := Label.new()
	high_label.text = "HIGH SCORE  %06d" % high_score
	high_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	high_label.add_theme_font_size_override("font_size", 20)
	box.add_child(high_label)
	var restart_button := _make_button("PLAY AGAIN", _restart)
	box.add_child(restart_button)
	box.add_child(_make_button("MAIN MENU", _main_menu))
	box.add_child(_make_button("QUIT", _quit_game))
	restart_button.grab_focus()


func _make_button(label: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size = Vector2(350.0, 48.0)
	button.add_theme_font_size_override("font_size", 20)
	button.pressed.connect(callback)
	return button


func _restart() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _main_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://ui/main_menu.tscn")


func _quit_game() -> void:
	get_tree().quit()
